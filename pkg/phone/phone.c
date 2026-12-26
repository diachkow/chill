// Calls the static methods of Phone.java. Every thread that gets here was started by Java, so none has to be attached.
#include <jni.h>
#include <stdarg.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

static JavaVM *vm;
static jclass phone;

static JNIEnv *java(void) {
    JNIEnv *env = NULL;
    return vm && (*vm)->GetEnv(vm, (void **)&env, JNI_VERSION_1_6) == JNI_OK ? env : NULL;
}

// Writes what went wrong into Android's log. Otherwise the next call into Java would end the app.
static bool failed(JNIEnv *env) {
    if (!(*env)->ExceptionCheck(env)) return false;
    (*env)->ExceptionDescribe(env);
    (*env)->ExceptionClear(env);
    return true;
}

static jmethodID method(JNIEnv *env, const char *name, const char *type) {
    jmethodID found = (*env)->GetStaticMethodID(env, phone, name, type);
    return failed(env) ? NULL : found;
}

bool chill_phone_load(uint64_t java_vm) {
    vm = (JavaVM *)(uintptr_t)java_vm;
    JNIEnv *env = java();
    if (!env) return false;
    jclass found = (*env)->FindClass(env, "dev/diachkow/chill/Phone");
    if (failed(env)) return false;
    phone = (*env)->NewGlobalRef(env, found);
    return phone != NULL;
}

static bool ask(const char *name) {
    JNIEnv *env = java();
    jmethodID id = env ? method(env, name, "()Z") : NULL;
    if (!id) return false;
    bool answer = (*env)->CallStaticBooleanMethod(env, phone, id);
    return !failed(env) && answer;
}

// Calls a method that gives nothing back, with arguments of exactly the types that `type` names.
static void tell(const char *name, const char *type, ...) {
    JNIEnv *env = java();
    jmethodID id = env ? method(env, name, type) : NULL;
    if (!id) return;
    va_list arguments;
    va_start(arguments, type);
    (*env)->CallStaticVoidMethodV(env, phone, id, arguments);
    va_end(arguments);
    failed(env);
}

bool chill_phone_is_dark(void) { return ask("isDark"); }
bool chill_phone_may_notify(void) { return ask("mayNotify"); }
void chill_phone_ask_to_notify(void) { tell("askToNotify", "()V"); }
void chill_phone_open_settings(void) { tell("openNotificationSettings", "()V"); }
void chill_phone_changed(void) { tell("changed", "()V"); }

// The length of the path, which is only there if it fits.
uint64_t chill_phone_folder(uint8_t *out, size_t room) {
    JNIEnv *env = java();
    jmethodID id = env ? method(env, "folder", "()[B") : NULL;
    if (!id) return 0;
    jbyteArray path = (*env)->CallStaticObjectMethod(env, phone, id);
    if (failed(env) || !path) return 0;
    jsize length = (*env)->GetArrayLength(env, path);
    if ((size_t)length <= room) (*env)->GetByteArrayRegion(env, path, 0, length, (jbyte *)out);
    (*env)->DeleteLocalRef(env, path);
    return (uint64_t)length;
}

static jbyteArray bytes(JNIEnv *env, const uint8_t *from, size_t length) {
    jbyteArray made = (*env)->NewByteArray(env, (jsize)length);
    if (failed(env)) return NULL;
    (*env)->SetByteArrayRegion(env, made, 0, (jsize)length, (const jbyte *)from);
    return made;
}

void chill_phone_show(uint64_t item, const uint8_t *text, size_t length) {
    JNIEnv *env = java();
    jbyteArray words = env ? bytes(env, text, length) : NULL;
    if (!words) return;
    tell("show", "(J[B)V", (jlong)item, words);
    (*env)->DeleteLocalRef(env, words);
}

void chill_phone_keep(const uint64_t *items, size_t count) {
    JNIEnv *env = java();
    jlongArray kept = env ? (*env)->NewLongArray(env, (jsize)count) : NULL;
    if (!env || failed(env)) return;
    (*env)->SetLongArrayRegion(env, kept, 0, (jsize)count, (const jlong *)items);
    tell("keepOnly", "([J)V", kept);
    (*env)->DeleteLocalRef(env, kept);
}

void chill_phone_wake_at(int64_t day, int32_t minute) { tell("wakeAt", "(JI)V", (jlong)day, (jint)minute); }
void chill_phone_reserve_edges(int32_t top, int32_t bottom) { tell("reserveEdges", "(II)V", (jint)top, (jint)bottom); }

bool chill_phone_has_widget(void) { return ask("hasWidget"); }

void chill_phone_show_widget(const uint8_t *text, size_t text_length, const uint8_t *when, size_t when_length, int32_t kind) {
    JNIEnv *env = java();
    if (!env) return;
    jbyteArray words = bytes(env, text, text_length), time = bytes(env, when, when_length);
    if (words && time) tell("showWidget", "([B[BI)V", words, time, (jint)kind);
    (*env)->DeleteLocalRef(env, words);
    (*env)->DeleteLocalRef(env, time);
}
