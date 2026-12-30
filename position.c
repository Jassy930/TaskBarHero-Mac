// Wine exposes the Mac's usable work area in Windows coordinates.
#define IMPORT(lib, result, name) __declspec(dllimport) result name
typedef unsigned int DWORD;
typedef void *Handle;
typedef struct { int left, top, right, bottom; } Rect;
IMPORT(kernel32, void, ExitProcess)(DWORD);
IMPORT(kernel32, Handle, OpenProcess)(DWORD, int, DWORD);
IMPORT(kernel32, int, QueryFullProcessImageNameA)(Handle, DWORD, char *, DWORD *);
IMPORT(kernel32, int, CloseHandle)(Handle);
IMPORT(kernel32, int, lstrcmpiA)(const char *, const char *);
IMPORT(user32, int, EnumWindows)(int (*)(Handle, long long), long long);
IMPORT(user32, int, IsWindowVisible)(Handle);
IMPORT(user32, int, IsIconic)(Handle);
IMPORT(user32, DWORD, GetWindowThreadProcessId)(Handle, DWORD *);
IMPORT(user32, int, GetWindowRect)(Handle, Rect *);
IMPORT(user32, int, SetWindowPos)(Handle, Handle, int, int, int, int, DWORD);
IMPORT(user32, int, SystemParametersInfoA)(DWORD, DWORD, void *, DWORD);

#ifdef TEST_WINDOW
IMPORT(user32, Handle, CreateWindowExA)(DWORD, const char *, const char *, DWORD,
    int, int, int, int, Handle, Handle, Handle, Handle);
#define TARGET "TBHPositionTest.exe"
#else
#define TARGET "TaskBarHero.exe"
#endif

static Handle target;
static int area;

static int findGame(Handle window, long long unused) {
    Rect rect;
    DWORD pid = 0;
    if (!IsWindowVisible(window) || IsIconic(window) || !GetWindowRect(window, &rect)) return 1;
    int size = (rect.right - rect.left) * (rect.bottom - rect.top);
    if (size <= area || !GetWindowThreadProcessId(window, &pid)) return 1;
    Handle process = OpenProcess(0x1000, 0, pid);  // PROCESS_QUERY_LIMITED_INFORMATION
    if (!process) return 1;
    char path[1024];
    DWORD n = sizeof(path);
    int ok = QueryFullProcessImageNameA(process, 0, path, &n);
    CloseHandle(process);
    if (!ok) return 1;
    while (n && path[n-1] != '\\') --n;
    if (!lstrcmpiA(path + n, TARGET)) {
        target = window;
        area = size;
    }
    return 1;
}

void mainCRTStartup(void) {
#ifdef TEST_WINDOW
    Handle sample = CreateWindowExA(0x80, "STATIC", "Position test", 0x90000000,
        100, 100, 160, 72, 0, 0, 0, 0);
    if (!sample) ExitProcess(5);
#endif
    Rect work, rect;
    EnumWindows(findGame, 0);
    if (!target) ExitProcess(2);
    if (!GetWindowRect(target, &rect) || !SystemParametersInfoA(0x30, 0, &work, 0)) ExitProcess(3);
    int x = work.left + (work.right - work.left - (rect.right - rect.left))/2;
    int y = work.bottom - (rect.bottom - rect.top);
    if (x < work.left) x = work.left;
    if (y < work.top) y = work.top;
    // Preserve the game's size, activation and stacking order.
    if (!SetWindowPos(target, 0, x, y, 0, 0, 0x15)) ExitProcess(4);
#ifdef TEST_WINDOW
    if (target != sample || !GetWindowRect(sample, &rect) ||
        rect.left != x || rect.bottom != work.bottom || rect.right - rect.left != 160) ExitProcess(6);
#endif
    ExitProcess(0);
}
