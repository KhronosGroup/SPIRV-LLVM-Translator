; An access chain into a cooperative matrix of 4-bit integers returns a pointer
; to a 4-bit component. In LLVM IR the component is a _BitInt(4), which is held
; in a byte in memory, so it is loaded and stored as an i8. The translator must
; still type the access chain as a pointer to the 4-bit component, and convert
; between the component and the byte around each load and store.

; RUN: llvm-as < %s -o %t.bc
; RUN: llvm-spirv %t.bc --spirv-ext=+SPV_KHR_cooperative_matrix,+SPV_INTEL_int4 -o %t.spv
; RUN: llvm-spirv %t.spv -to-text -o %t.spt
; RUN: FileCheck < %t.spt %s --check-prefixes=CHECK-SPIRV,CHECK-SPIRV-TYPED-PTR
; RUN: %if spirv-tools %{ spirv-val %t.spv %}

; RUN: llvm-spirv -r %t.spv -o %t.rev.bc
; RUN: llvm-dis < %t.rev.bc | FileCheck %s --check-prefix=CHECK-LLVM

; RUN: llvm-spirv %t.bc --spirv-ext=+SPV_KHR_cooperative_matrix,+SPV_INTEL_int4,+SPV_KHR_untyped_pointers -o %t.spv
; RUN: llvm-spirv %t.spv -to-text -o %t.spt
; RUN: FileCheck < %t.spt %s --check-prefixes=CHECK-SPIRV,CHECK-SPIRV-UNTYPED-PTR
; RUN: %if spirv-tools %{ spirv-val %t.spv %}

; CHECK-SPIRV-DAG: TypeInt [[#Int8:]] 8 0
; CHECK-SPIRV-DAG: TypeInt [[#Int4:]] 4 0
; CHECK-SPIRV-DAG: TypeCooperativeMatrixKHR [[#Matrix:]] [[#Int4]]
; CHECK-SPIRV-TYPED-PTR-DAG: TypePointer [[#Int4Ptr:]] 7 [[#Int4]]
; CHECK-SPIRV-UNTYPED-PTR-DAG: TypeUntypedPointerKHR [[#Int4Ptr:]] 7

; CHECK-SPIRV-TYPED-PTR: AccessChain [[#Int4Ptr]] [[#Lo:]] [[#]] [[#]]
; CHECK-SPIRV-TYPED-PTR: AccessChain [[#Int4Ptr]] [[#Hi:]] [[#]] [[#]]
; CHECK-SPIRV-UNTYPED-PTR: UntypedAccessChainKHR [[#Int4Ptr]] [[#Lo:]] [[#Matrix]] [[#]] [[#]]
; CHECK-SPIRV-UNTYPED-PTR: UntypedAccessChainKHR [[#Int4Ptr]] [[#Hi:]] [[#Matrix]] [[#]] [[#]]
; CHECK-SPIRV: Load [[#Int4]] [[#LoVal:]] [[#Lo]]
; CHECK-SPIRV: UConvert [[#Int8]] [[#]] [[#LoVal]]
; CHECK-SPIRV: Load [[#Int4]] [[#HiVal:]] [[#Hi]]
; CHECK-SPIRV: UConvert [[#Int8]] [[#]] [[#HiVal]]
; CHECK-SPIRV: UConvert [[#Int4]] [[#LoNew:]] [[#]]
; CHECK-SPIRV: Store [[#Lo]] [[#LoNew]]
; CHECK-SPIRV: UConvert [[#Int4]] [[#HiNew:]] [[#]]
; CHECK-SPIRV: Store [[#Hi]] [[#HiNew]]

; CHECK-LLVM: [[LO:%[A-Za-z0-9.]+]] = call spir_func ptr @_Z19__spirv_AccessChain
; CHECK-LLVM: [[HI:%[A-Za-z0-9.]+]] = call spir_func ptr @_Z19__spirv_AccessChain
; CHECK-LLVM: [[LOVAL:%[A-Za-z0-9.]+]] = load i4, ptr [[LO]]
; CHECK-LLVM: zext i4 [[LOVAL]] to i8
; CHECK-LLVM: [[HIVAL:%[A-Za-z0-9.]+]] = load i4, ptr [[HI]]
; CHECK-LLVM: zext i4 [[HIVAL]] to i8
; CHECK-LLVM: [[LONEW:%[A-Za-z0-9.]+]] = trunc i8 %{{.*}} to i4
; CHECK-LLVM: store i4 [[LONEW]], ptr [[LO]]
; CHECK-LLVM: [[HINEW:%[A-Za-z0-9.]+]] = trunc i8 %{{.*}} to i4
; CHECK-LLVM: store i4 [[HINEW]], ptr [[HI]]

target datalayout = "e-i64:64-v16:16-v24:32-v32:32-v48:64-v96:128-v192:256-v256:256-v512:512-v1024:1024-n8:16:32:64"
target triple = "spir64-unknown-unknown"

; Read the pair of 4-bit components I and I + 1 into a byte, low nibble first,
; flip one bit of each, and write them back, as the element wise operations of
; a 4-bit joint_matrix do.
define spir_func void @flip(i64 %I) {
entry:
  %M = alloca target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0), align 8
  %Obj = call spir_func target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0) @_Z26__spirv_CompositeConstruct(i4 0)
  store target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0) %Obj, ptr %M, align 8
  %I1 = add i64 %I, 1
  ; unsigned _BitInt(4) *__spirv_AccessChain<unsigned _BitInt(4)>(void *, unsigned long)
  %Lo = call spir_func ptr @_Z19__spirv_AccessChainIDU4_EPT_Pvm(ptr %M, i64 %I)
  %Hi = call spir_func ptr @_Z19__spirv_AccessChainIDU4_EPT_Pvm(ptr %M, i64 %I1)
  ; At -O2 the _BitInt(4) loads and stores are byte wide and masked, with no
  ; trunc or zext left.
  %LoByte = load i8, ptr %Lo, align 1
  %LoVal = and i8 %LoByte, 15
  %HiByte = load i8, ptr %Hi, align 1
  %HiShl = shl i8 %HiByte, 4
  %Packed = or disjoint i8 %LoVal, %HiShl
  %Flipped = xor i8 %Packed, 17
  %LoNew = and i8 %Flipped, 15
  store i8 %LoNew, ptr %Lo, align 1
  %HiNew = lshr i8 %Flipped, 4
  store i8 %HiNew, ptr %Hi, align 1
  ret void
}

declare spir_func target("spirv.CooperativeMatrixKHR", i4, 3, 8, 64, 0) @_Z26__spirv_CompositeConstruct(i4)

declare spir_func ptr @_Z19__spirv_AccessChainIDU4_EPT_Pvm(ptr, i64)
