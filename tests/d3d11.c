// A tiny Windows swap chain exercises presentation, not just DLL loading.
#define IMPORT(lib, result, name) __declspec(dllimport) result name
typedef unsigned int UINT;
typedef void *HANDLE;
typedef struct {
    UINT width, height, rateNumerator, rateDenominator, format, scanline, scaling;
    UINT samples, quality, usage, buffers;
    HANDLE window;
    UINT windowed, swapEffect, flags;
} SwapDesc;
IMPORT(user32, HANDLE, CreateWindowExA)(UINT, const char *, const char *, UINT,
    int, int, int, int, HANDLE, HANDLE, HANDLE, HANDLE);
IMPORT(d3d11, int, D3D11CreateDeviceAndSwapChain)(HANDLE, UINT, HANDLE, UINT, const UINT *,
    UINT, UINT, SwapDesc *, void ***, HANDLE *, UINT *, HANDLE *);
IMPORT(kernel32, void, ExitProcess)(UINT);
IMPORT(user32, int, EnableMouseInPointer)(int);
IMPORT(user32, int, IsMouseInPointerEnabled)(void);
void mainCRTStartup(void) {
    if (!EnableMouseInPointer(1) || !IsMouseInPointerEnabled()) ExitProcess(4);
    HANDLE window = CreateWindowExA(0x08000080, "STATIC", "TBH D3D11 check", 0x90000000,
        0, 0, 32, 32, 0, 0, 0, 0);
    if (!window) ExitProcess(1);
    // BGRA8, render target, windowed, hardware feature level 11_0.
    SwapDesc desc = {32, 32, 0, 1, 87, 0, 0, 1, 0, 32, 2, window, 1, 0, 0};
    UINT level = 0xb000, actual = 0;
    HANDLE device, context;
    void **swap;
    int hr = D3D11CreateDeviceAndSwapChain(0, 1, 0, 0, &level, 1, 7,
        &desc, &swap, &device, &actual, &context);
    if (hr < 0 || actual != level || !swap) ExitProcess(2);
    typedef int (*Present)(void *, UINT, UINT);
    Present present = ((Present *)*swap)[8];
    ExitProcess(present(swap, 0, 0) != 0 ? 3 : 0);
}
