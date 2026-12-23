; RUN: llvm-as %s -o %t.bc
; RUN: llvm-spirv %t.bc --spirv-ext=+SPV_KHR_untyped_pointers -spirv-text -o - | FileCheck %s --implicit-check-not=Bitcast
; RUN: llvm-spirv %t.bc --spirv-ext=+SPV_KHR_untyped_pointers -o %t.spv
; RUN: spirv-val %t.spv
; RUN: llvm-spirv -r %t.spv -o - | llvm-dis -o - | FileCheck %s --check-prefix=CHECK-LLVM

; OpBitcast between equal types is invalid.

target datalayout = "e-i64:64-v16:16-v24:32-v32:32-v48:64-v96:128-v192:256-v256:256-v512:512-v1024:1024-G1"
target triple = "spir64-unknown-unknown"

; CHECK: Phi [[#Ty:]] [[#]] [[#]] [[#]] [[#Fwd:]] [[#]]
; CHECK: UntypedInBoundsPtrAccessChainKHR [[#Ty]] [[#Next:]]
; CHECK: CopyObject [[#Ty]] [[#Fwd]] [[#Next]]
; CHECK: Store [[#Next]]
; CHECK-NOT: CopyObject
; CHECK: FunctionEnd

; CHECK-LLVM-LABEL: define spir_func void @debug(ptr addrspace(1) %a)
; CHECK-LLVM: store i32 0, ptr addrspace(1) %a, align 4, !dbg ![[#Loc:]]
define spir_func void @debug(ptr addrspace(1) %a) !dbg !6 {
entry:
  %cast = bitcast ptr addrspace(1) %a to ptr addrspace(1), !dbg !8
  store i32 0, ptr addrspace(1) %cast, !dbg !9
  ret void, !dbg !9
}

; CHECK-LLVM-LABEL: define spir_func void @f(ptr addrspace(1) %a, i1 %c)
; CHECK-LLVM: %fwd = bitcast ptr addrspace(1) %next to ptr addrspace(1)

define spir_func void @f(ptr addrspace(1) %a, i1 %c) {
entry:
  br label %loop

loop:
  %p = phi ptr addrspace(1) [ %a, %entry ], [ %fwd, %loop ]
  %next = getelementptr inbounds i32, ptr addrspace(1) %p, i64 1
  %fwd = bitcast ptr addrspace(1) %next to ptr addrspace(1)
  %plain = bitcast ptr addrspace(1) %next to ptr addrspace(1)
  store i32 0, ptr addrspace(1) %plain
  br i1 %c, label %exit, label %loop

exit:
  ret void
}

; CHECK-LLVM-LABEL: define spir_func void @integer(i32 %a, i1 %c)
; CHECK-LLVM-NEXT: entry:
; CHECK-LLVM-NEXT: alloca i32
; CHECK-LLVM-NEXT: br label %loop
; CHECK-LLVM-NOT: alloca
define spir_func void @integer(i32 %a, i1 %c) {
entry:
  br label %loop

loop:
  %p = phi i32 [ %a, %entry ], [ %fwd, %loop ]
  %next = add i32 %p, 1
  %fwd = bitcast i32 %next to i32
  br i1 %c, label %exit, label %loop

exit:
  ret void
}

; CHECK-LLVM-LABEL: define spir_func void @decorated(ptr addrspace(1) %a)
; CHECK-LLVM: %dec = bitcast ptr addrspace(1) %a to ptr addrspace(1)
; CHECK-LLVM: call ptr addrspace(1) @llvm.ptr.annotation.p1.p0(ptr addrspace(1) %dec,
define spir_func void @decorated(ptr addrspace(1) %a) {
entry:
  %dec = bitcast ptr addrspace(1) %a to ptr addrspace(1), !spirv.Decorations !0
  store i32 0, ptr addrspace(1) %dec
  ret void
}

; CHECK-LLVM: ![[#Loc]] = !DILocation(line: 3,

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!4, !5}

!0 = !{!1}
!1 = !{i32 5635, !"decoration"}
!2 = distinct !DICompileUnit(language: DW_LANG_C99, file: !3, emissionKind: FullDebug)
!3 = !DIFile(filename: "a.c", directory: "/")
!4 = !{i32 7, !"Dwarf Version", i32 4}
!5 = !{i32 2, !"Debug Info Version", i32 3}
!6 = distinct !DISubprogram(name: "debug", scope: !3, file: !3, line: 1, type: !7, unit: !2, spFlags: DISPFlagDefinition)
!7 = !DISubroutineType(types: !{null})
!8 = !DILocation(line: 2, column: 1, scope: !6)
!9 = !DILocation(line: 3, column: 1, scope: !6)
