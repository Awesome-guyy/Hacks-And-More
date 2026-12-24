#To be inserted at 805367c8
; calc_dpd_variable
stw r0, 0x24(sp)

; player using real pointer? (gravity already valid)
cmpwi r4, 0x0
bne- NO_CLASSIC

; check for Classic Controller
lbz r0, 0x5C(r3)
cmpwi r0, 0x2
bne- NO_CLASSIC

; magic
bl GRAB
MAGIC:
GETASPECT: .int 0x805159a8 ; PUT THE ADDRESS FOR SCGetAspectRatio HERE!
ASPECT: .float 1.3333333333
MULTIPLIER: .float 0.015 ; pointer speed
TIMER: .hword 0
.hword 0
.hword 0
.hword 0
DEADZONE: .float 0.1
MAX_RANGE: .float 1.0
GRAB:
mflr r5
stw r5, 0x0C(sp) ; save magic pointer

; handle four separate timers for multiplayer
slwi r7, r25, 0x1 ; player index
addi r7, r7, TIMER-MAGIC

STICK_WAKE:
lfs f0, 0x74(r3)
fabs f0, f0
lfs f1, 0x78(r3)
fabs f1, f1
fadd f0, f0, f1
lfs f2, DEADZONE-MAGIC(r5)
fcmpo cr0, f0, f2
blt- CHECK_TIMER
li r6, 300
b DELTA

; check pointer sleep timer
CHECK_TIMER:
lhax r6, r5, r7
cmplwi r6, 0x0
ble- NO_CLASSIC
subi r6, r6, 0x1

DELTA:
sthx r6, r5, r7
li r6, 0x2
stb r6, 0x5E(r3)
lwz r12, GETASPECT-MAGIC(r5) ; SCGetAspectRatio()
mtlr r12
blrl
cmpwi r3, 0x1
mr r3, r31 ; restore input pointer
lwz r5, 0x0C(sp) ; restore magic pointer

lfs f2, ASPECT-MAGIC(r5)
bne- FULLSCREEN
fmuls f2, f2, f2 ; widescreen
FULLSCREEN:
lfs f3, MULTIPLIER-MAGIC(r5)

; pointer X axis
lfs f0, 0x20(r3)
lfs f1, 0x74(r3) ; right stick X
fdiv f1, f1, f2 ; divide by aspect ratio
bl RANGE_CHECK
stfs f0, 0x20(r3)

; pointer Y axis
lfs f0, 0x24(r3)
lfs f1, 0x78(r3) ; right stick Y
fneg f1, f1

bl RANGE_CHECK
stfs f0, 0x24(r3)

RETURN:
lwz r0, 0x24(sp)
mtlr r0
addi sp, sp, 0x20
blr

RANGE_CHECK:
fmadd f0, f1, f3, f0
lfs f1, MAX_RANGE-MAGIC(r5)
fcmpu cr0, f0, f1
blt CHECK_NEGATIVE
fmr f0, f1
b IN_RANGE

CHECK_NEGATIVE:
fneg f1, f1
fcmpu cr0, f0, f1
bgt IN_RANGE
fmr f0, f1

IN_RANGE:
blr

NO_CLASSIC:
