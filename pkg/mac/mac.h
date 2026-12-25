#include <stdint.h>

// What happened outside the windows. The numbers are those of `Event.of` in mac.blood.
enum { CHILL_ICON = 1, CHILL_ADD = 2, CHILL_OPEN = 3, CHILL_DONE = 4, CHILL_AWAY = 5, CHILL_REOPEN = 6, CHILL_QUIT = 7, CHILL_SHUTDOWN = 8 };

// From any thread. `item` is 0 where there is none.
void chill_mac_tell(uint32_t what, uint64_t item);
