# 코드 스타일링
1. 모든 변수와 함수, signal의 반환, 인자 타입을 명시하시오.
2. 모든 rvalue의 literal을 명시하시오. 예: %'String', 3.0
3. 코드 선언의 순서는 
  extends > signal > export var > onready var > 일회성 기본 콜백 > 다회성 기본 콜백. \_process 등 > 헬퍼/커스텀 함수 > 기본 시그널 콜백
4. private와 public을 구분하여 underscore을 덧붙이시오.
