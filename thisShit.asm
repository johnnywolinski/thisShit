format PE64 console
entry start

include 'win64a.inc'

SMALL = 1
BIG   = 2
CHAR  = 3

macro smallAssNumber name, value {
    name dd value
    name#_type = SMALL
}

macro bigAssNumber name, value {
    name dq value
    name#_type = BIG
}

macro __load_to_rax op {
    if op eqtype 0
        mov     rax, op
    else
        if defined op#_type
            if op#_type = SMALL
                movsxd  rax, dword [op]
            else if op#_type = BIG
                mov     rax, [op]
            else if op#_type = CHAR
                display 'addThisShit: first arg is CHAR (not allowed)',13,10
                err
            end if
        else
            mov     rax, op
        end if
    end if
}

macro __load_to_rbx op {
    if op eqtype 0
        mov     rbx, op
    else
        if defined op#_type
            if op#_type = SMALL
                movsxd  rbx, dword [op]
            else if op#_type = BIG
                mov     rbx, [op]
            else if op#_type = CHAR
                display 'addThisShit: second arg is CHAR (not allowed)',13,10
                err
            end if
        else
            mov     rbx, op
        end if
    end if
}

macro addThisShit a, b {
    __load_to_rax a
    __load_to_rbx b
    add     rax, rbx
}

macro FINISH {
    mov     ecx, eax
    sub     rsp, 40h
    call    [ExitProcess]
}

section '.text' code readable executable
start:
    addThisShit  smallA, smallB
    addThisShit  bigA, smallA
    addThisShit  42, bigA
    FINISH

section '.data' data readable writeable
smallAssNumber smallA, -5
smallAssNumber smallB, 12
bigAssNumber   bigA, 3000000000

section '.idata' import data readable writeable
library kernel32, 'kernel32.dll'
import  kernel32, \
    ExitProcess, 'ExitProcess'
