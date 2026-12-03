    .syntax unified
    .cpu cortex-m3
    .thumb
    .section .vectors,"a",%progbits
    .balign 128
    .word __stack_end
    .word _start_ram
    .rept 14
    .word __gnat_template_unsupported
    .endr

    .text
    .global _start_ram
    .type _start_ram, %function
    .thumb_func
_start_ram:
    ldr sp, =__stack_end
    ldr r0, =__bss_start
    ldr r1, =__bss_end
    movs r2, #0
.Lclear_bss:
    cmp r0, r1
    bhs .Linitialize
    str r2, [r0], #4
    b .Lclear_bss
.Linitialize:
    bl _ada_setup_board
    bl __libc_init_array
    bl main
    bl exit
.Lstop:
    b .Lstop
    .size _start_ram, . - _start_ram

    .global __aeabi_idiv0
    .type __aeabi_idiv0, %function
    .thumb_func
__aeabi_idiv0:
    b __gnat_template_unsupported
    .size __aeabi_idiv0, . - __aeabi_idiv0

    .global __aeabi_ldiv0
    .type __aeabi_ldiv0, %function
    .thumb_func
__aeabi_ldiv0:
    b __gnat_template_unsupported
    .size __aeabi_ldiv0, . - __aeabi_ldiv0

    .global __aeabi_unwind_cpp_pr0
    .type __aeabi_unwind_cpp_pr0, %function
    .thumb_func
__aeabi_unwind_cpp_pr0:
    b __gnat_template_unsupported
    .size __aeabi_unwind_cpp_pr0, . - __aeabi_unwind_cpp_pr0

    .global __aeabi_unwind_cpp_pr1
    .type __aeabi_unwind_cpp_pr1, %function
    .thumb_func
__aeabi_unwind_cpp_pr1:
    b __gnat_template_unsupported
    .size __aeabi_unwind_cpp_pr1, . - __aeabi_unwind_cpp_pr1

    .global __aeabi_unwind_cpp_pr2
    .type __aeabi_unwind_cpp_pr2, %function
    .thumb_func
__aeabi_unwind_cpp_pr2:
    b __gnat_template_unsupported
    .size __aeabi_unwind_cpp_pr2, . - __aeabi_unwind_cpp_pr2
