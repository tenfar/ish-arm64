# ARM64 VDSO Build Configuration
#
# The VDSO gets inserted into the address space of emulated processes, so it
# needs to be compiled as an aarch64 ELF shared library. This requires a cross
# compiler and linker.
#
# On macOS, you need an aarch64 cross-compiler toolchain.
# On Linux, you can use the native compiler if running on arm64, or a cross compiler.

# Try to find an aarch64 compiler
clang = find_program('/usr/local/opt/llvm/bin/clang', '/usr/local/opt/llvm/bin/clang', '/opt/local/bin/clang', 'clang', required: false)
vdso_ld = find_program('/opt/homebrew/opt/lld/bin/ld.lld', '/opt/homebrew/opt/lld/bin/ld.lld', 'ld.lld', required: false)
build_vdso = find_program('build_vdso.sh')

if clang.found() and vdso_ld.found() and build_vdso.found()
    # Compile and link are split (build_vdso.sh) because the Homebrew clang
    # driver rejects -fuse-ld=lld on this toolchain; ld.lld links directly.
    vdso = custom_target('vdso-arm64',
        input: ['vdso.S', 'vdso.c', 'vdso.lds'],
        output: 'libvdso.so.elf',
        command: [build_vdso, clang, vdso_ld, '@INPUT0@', '@INPUT1@', '@INPUT2@', '@OUTPUT@'] + get_option('vdso_c_args').split())
else
    # Create a dummy vdso target if no toolchain is available
    # This allows building for ARM64 guest even without a vdso
    message('ARM64 VDSO: No suitable cross-compiler or linker found, VDSO will not be built')
    # Create an empty file as placeholder
    vdso = custom_target('vdso-arm64-stub',
        output: 'libvdso.so.elf',
        command: ['touch', '@OUTPUT@'])
endif
