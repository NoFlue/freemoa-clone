# Freemoa Client 작업 기록

## 프로젝트 개요
- Flutter 웹 기반의 Freemoa 아웃소싱 중개 플랫폼 클론 클라이언트이다.
- 기획 기준 파일은 `plan/plan.md`, 엔티티 기준 파일은 `plan/erd.puml`이다.
- 런타임 코드는 `lib/` 아래에 둔다.
- PrimaryColor는 주황색(`0xFFFF6B00`)을 기준으로 통일한다.

## 요청 의도 정리
- 변경된 `plan/plan.md`와 첨부 이미지를 기준으로 기존 프로토타입 화면을 본 코드 전환 단계에 맞게 재설계/재디자인한다.
- 프로젝트 상세 페이지, 상주/도급 지원서 분기, 개발자 마이페이지 상세 흐름, 프로필 관리 디자인을 반영한다.
- 코드 작성 후 검수, 리뷰, 리팩토링, 테스트를 반복해 허점을 줄인다.
- API 명세서를 참고하여 모든 페이지의 조회/등록/수정 흐름을 실제 API 호출 기반으로 연결한다.
- 의뢰자 마이페이지의 내 의뢰 프로젝트 목록과 개발자 마이페이지의 내 지원 목록이 비어 보이는 Flutter 매핑/필터 문제를 해결한다.
- 직전 제거했던 지역 관련 데이터는 다시 롤백하여 모델, API payload, 화면 입력/표시에 유지한다.
- 프로필 이미지 업데이트 버튼을 누르면 로컬 컴퓨터에서 이미지를 선택하고 업로드할 수 있게 한다.
- 프로필 이미지 업로드 후 서버/DB 저장은 성공하지만 프론트에서 이미지가 표시되지 않는 문제를 해결한다.
- 프로젝트 목록의 고용형태 필터, 정렬, 페이지네이션을 프론트 로컬 처리 대신 `/api/projects` 백엔드 쿼리와 응답 메타데이터 기준으로 처리한다.
- 개발자가 마이페이지 상세보기 후 `나의 지원서 보기`를 눌렀을 때 DB에 저장된 자신의 지원서가 상주/도급 상세값까지 그대로 채워져 보이게 한다.
- 의뢰자가 마이페이지 상세보기에서 자신의 프로젝트 지원자 목록을 조회할 때 경로의 의뢰 프로젝트 id를 기준으로 지원자 목록을 매핑하고, 지원자 상세보기는 기존 지원서 페이지를 읽기 전용으로 재사용한다.
- 프로젝트 마감 일정은 임시 오늘 날짜 fallback이 아니라 서버 응답의 `recruitDeadline` 값을 우선 사용한다.
- 프로젝트 목록 카드에서 의뢰자 정보와 상세보기 버튼을 하단 왼쪽/오른쪽으로 분리 배치한다.
- 개발자 지원서의 지원 내용 검증에서 이메일과 `010-1234-5678`, `01012345678` 형식 전화번호를 정확히 차단한다.
- 프로젝트 상세 진입 시 백엔드가 내려준 `skills`가 `기술 협의`로 덮이는 상태 병합/파싱 문제를 해결한다.
- 개발자가 `나의 지원서 보기`를 열 때 `/developer/applications/{applicationId}` 단건 응답으로 지원서 내용을 보강 조회한다.
- 의뢰자 지원자 목록과 개발자 지원 프로젝트 목록에서 지원 금액이 0원으로 표시되는 지원서 금액 파싱/상세 보강 문제를 해결한다.
- 개발자 마이페이지의 지원 프로젝트 목록 항목은 프로젝트명, 의뢰자 제시 예상 금액, 지원자 수, 의뢰자 제시 과업일수를 표시한다.
- 개발자 마이페이지 프로필 폼에서 `형태`와 `경력 연수`를 같은 행의 1:1 비율로 배치한다.
- 프로젝트 리스트 페이지에서 백엔드 쿼리로 가져온 현재 프로젝트 목록을 대상으로 프로젝트 제목과 기술 스택 키워드 프론트 검색을 활성화한다.

## 확인한 변경 요구사항
- 프로젝트 찾기 페이지에서 프로젝트를 클릭하면 프로젝트 상세 정보 페이지로 이동한다.
- 프로젝트 상세 정보는 상단 상태/등록일/제목/메트릭/관련기술, 탭, 요약, 업무내용으로 구성한다.
- 개발자 계정에서 상세 페이지 우측에 프로젝트 지원 또는 나의 지원서 보기 버튼을 제공한다.
- 프로젝트 지원서는 고용 형태에 따라 입력 항목이 달라진다.
  - 상주: 작업 기간, 지원 금액, 지원 내용
  - 도급: 기술 구분, 연차 구분, 인원수, 임금, 지원 내용
- 지원 내용에 이메일 또는 전화번호가 포함되면 Regex 검사를 통해 제출을 거부한다.
- 프로젝트 목록 카드 하단은 의뢰자 정보를 왼쪽, 상세보기 버튼을 오른쪽에 두고 좁은 화면에서는 세로로 배치한다.
- 개발자 마이페이지 프로젝트 관리는 탭, 상태 카운트, 검색, 한 줄 프로젝트 목록 형태로 구성한다.
- 개발자 프로필 관리는 첨부 이미지처럼 라벨-입력 폼 구조와 주황색 체크/버튼 스타일을 사용한다.
- API 기본 주소는 `http://localhost:8080`, 프론트 실행 주소와 다르므로 `FREEMOA_API_BASE_URL` 빌드 환경값으로 교체할 수 있게 한다.
- 백엔드는 세션 기반 인증과 `JSESSIONID` 쿠키를 사용하므로 Dio 요청에 `withCredentials` 옵션을 포함한다.
- 로그인, 프로젝트 목록/상세, 프로젝트 의뢰, 프로젝트 지원, 개발자 프로필, 개발자 지원 내역, 의뢰자 프로젝트/지원자 조회를 API로 연결한다.
- API 명세와 기획의 지원서 연락처 정책이 충돌한다. 현재 프론트는 기획서의 직접 연락처 차단 규칙을 우선 적용하고, 서버 검증 실패는 API 메시지로 노출한다.
- 마이페이지 전용 API는 이미 내 데이터만 반환하므로 응답에 `clientId` 또는 `developerId`가 없을 때 현재 로그인 사용자 id를 fallback으로 사용한다.
- 지역 관련 필드(`regionName`, `clientRegionName`, `meetingRegionText`)는 Flutter 도메인/화면/API 요청에 다시 유지한다.
- 개발자 프로필 이미지 업데이트는 웹 파일 선택창으로 이미지를 고른 뒤 `/api/developer/profile/image` multipart 요청을 보낸다.
- 서버가 프로필 이미지 경로를 상대 경로로 내려주는 경우 API 기본 주소 기준 절대 URL로 변환하고, 업로드 직후에는 캐시 무효화 쿼리를 붙여 새 이미지를 다시 요청한다.

## ERD 반영 설계
- `UserAccount`: `users`, `roles`를 반영한 사용자/역할 모델이며 지역명을 포함한다.
- `DeveloperProfile`: `developer_profiles`, `developer_support_fields`, `developer_search_tags`를 반영하며 지역명을 포함한다.
- `Project`: `projects`, `project_fields`를 반영하며 `required_tech_stack_tags`, 진행 분류, 예상 킥오프 정보를 화면용 필드로 포함한다.
- `ProjectApplication`: `project_applications`의 공통 지원서 정보다.
- `OnsiteApplicationDetail`: `onsite_application_details`에 대응하며 작업 기간과 지원 금액을 가진다.
- `OutsourcingApplicationDetail`: `outsourcing_application_details`에 대응하며 기술 구분, 연차 구분, 인원수, 1인당 임금을 가진다.

## 클래스 및 상호작용 설계
- `FreemoaApp`: 앱 테마와 `MaterialApp.router`를 초기화한다.
- `appRouter`: 로그인, 프로젝트 찾기, 프로젝트 상세, 프로젝트 의뢰, 프로젝트 지원, 마이페이지 라우트를 연결한다.
- `AppController`: Riverpod `Notifier`로 메모리 상태를 관리한다.
- `AppScope`: `riverpod` 코어 `ProviderContainer`를 Flutter 위젯 트리에 연결한다.
- `ProjectTopSummary`, `ProjectSummaryRows`, `ProjectWorkDescription`: 상세/지원/마이페이지에서 공유하는 프로젝트 요약 컴포넌트다.
- `ContactValidator`: 지원 내용에서 이메일/전화번호 포함 여부를 검증한다.
- `FreemoaApiClient`: Spring Boot API 명세의 인증/프로젝트/지원서/프로필 엔드포인트를 호출하는 Dio 클라이언트다.
- `api_mappers`: API 응답/요청 payload와 화면 도메인 모델 사이의 변환을 담당한다.

## 알고리즘
- 로그인:
  1. 이메일, 비밀번호, 역할을 입력받는다.
  2. `/api/auth/login`으로 로그인하고 세션 쿠키를 유지한다.
  3. 로그인 성공 후 역할에 맞는 프로젝트/프로필/지원 내역을 새로 불러온다.
  4. 백엔드 미연결 또는 인증 실패 시 로컬 더미 로그인 없이 안내 배너를 보여준다.
- 프로젝트 찾기:
  1. 진입 시 `/api/projects?page=0&size=4`로 목록을 불러온다.
  2. 고용 형태 필터는 `type=OUTSOURCING|ONSITE`, 정렬은 `sort=deadline|budgethigh|budgetlow|lastest` API 파라미터로 요청한다.
  3. 페이지 이동은 `page`, `size` API 파라미터로 요청하고, 응답의 `totalPages`, `size`, 현재 페이지 값을 화면 페이지네이션에 반영한다.
  4. 프로젝트 카드를 클릭하면 프로젝트 상세 페이지로 이동한다.
- 프로젝트 상세:
  1. 라우트의 프로젝트 id로 `/api/projects/{projectId}`를 조회한다.
  2. 요약/업무내용을 공통 컴포넌트로 표시한다.
  3. 개발자는 지원 또는 나의 지원서 보기, 의뢰자는 지원자 관리 CTA를 본다.
- 프로젝트 지원:
  1. 프로젝트의 `employmentType`을 기준으로 상주/도급 입력 폼을 분기한다.
  2. 숫자 입력과 지원 내용을 검증한다.
  3. 지원 내용에 이메일/전화번호가 포함되면 저장을 차단한다.
  4. `/api/projects/{projectId}/applications`로 지원서를 제출한다.
  5. 백엔드 미연결 시 로컬 지원서를 생성하지 않고 API 오류 메시지를 표시한다.
- 마이페이지:
  1. 의뢰자는 `/api/client/projects`, `/api/client/projects/{projectId}/applications`, `/api/client/projects/applications/{applicationId}`로 의뢰 프로젝트/지원자 목록/지원서 상세를 확인한다.
  2. 개발자는 `/api/developer/applications`로 지원 프로젝트 목록을 확인하고 상세 페이지로 이동한다.
  3. 개발자는 `/api/developer/profile` 조회/수정으로 프로필 정보와 검색태그를 최대 5개까지 저장한다.
  4. 의뢰자 전용 프로젝트 응답에 `clientId`가 없으면 현재 로그인 사용자 id를 주입해 `requestedProjects` 필터에서 누락되지 않게 한다.
  5. 개발자 전용 지원서 응답에 `developerId`가 없으면 현재 로그인 사용자 id를 주입해 `myApplications` 필터에서 누락되지 않게 한다.
  6. 개발자 지원서 응답에 중첩 `project`가 없고 `projectId`만 있는 경우에는 지원서를 먼저 보존하고 해당 프로젝트 상세를 추가 조회해 목록 행이 숨겨지지 않게 한다.
  7. 프로필 이미지 업데이트 버튼을 누르면 이미지 파일 선택창을 열고 선택한 이미지를 multipart로 업로드한 뒤 프로필을 다시 조회한다.
  8. 프로필 이미지 URL은 절대 URL로 정규화하고, 업로드 직후 다시 조회한 URL에는 캐시 무효화 쿼리를 붙인다.
  9. 개발자 지원 목록 응답이 프로젝트 정보를 중첩 객체로 주거나 `projectId`만 주는 경우에도 지원서를 먼저 보존하고, 빠진 프로젝트 상세는 `/api/projects/{projectId}`로 보강한다.
  10. 의뢰자 지원자 목록 응답에 `projectId`가 없으면 `/api/client/projects/{projectId}/applications` 경로의 프로젝트 id를 지원서에 주입한다.
  11. 지원서 단건 응답의 `onsiteApplicationDetail`/`outsourcingApplicationDetail` 중첩 데이터를 읽어 기존 지원서 페이지 입력 컨트롤에 채운다.
  12. 지원서 상세 route는 기존 프로젝트 지원 페이지를 읽기 전용으로 열어 제출 버튼과 입력 편집을 막는다.

## 주요 수정 사항
- `lib/app/app.dart`: 앱 이름을 `FreemoaApp`으로 변경하고 주황 PrimaryColor 기반 테마를 재구성했다.
- `lib/app/router.dart`: `/projects/:id` 프로젝트 상세 라우트를 추가했다.
- `lib/app/router.dart`: 의뢰자 지원자 상세를 위한 `/projects/:projectId/applications/:applicationId` 읽기 전용 지원서 라우트를 추가했다.
- `lib/app/router.dart`: 개발자 지원서 route가 `applicationId` 쿼리를 읽어 기존 지원서 단건 조회에 사용할 수 있게 했다.
- `lib/core/formatters.dart`: 숫자, 만원 단위 금액, 날짜, D-day 포맷터를 추가했다.
- `lib/core/theme/app_colors.dart`: 공통 색상 토큰을 추가했다.
- `lib/core/validation/contact_validator.dart`: 지원서 연락처 포함 차단 검증을 추가했다.
- `lib/data/freemoa_api_client.dart`: API 명세의 인증, 프로젝트, 지원서, 개발자/의뢰자 전용 엔드포인트를 Dio로 연결했다. 프로젝트 목록 쿼리의 `type`, `sort`, `page`, `size`를 전달하고, 이미지 리소스 URL 정규화 유틸을 추가했다.
- `lib/data/api_mappers.dart`: API 응답 구조(`content`, `data`, `items` 등)와 금액 단위 변환, enum code 변환, 오류 메시지 변환을 추가하고 더미 데이터 유지 문구를 제거했다. 마이페이지 전용 응답의 owner id fallback과 지역 필드 롤백을 반영했으며, 프로젝트 페이지 메타데이터 파서를 추가했다.
- `lib/data/api_mappers.dart`: 단건 응답 wrapper(`data`, `result`), 중첩 `project`/`developer`, `onsiteApplicationDetail`/`outsourcingApplicationDetail`을 읽도록 지원서/프로젝트 파서를 보강했다. `recruitDeadline` 계열 키를 우선 파싱해 마감일이 오늘로 fallback되는 상황을 줄였다.
- `lib/data/api_mappers.dart`: 중첩 `project` 바깥에 함께 내려오는 `skills`를 잃지 않도록 프로젝트 파싱 소스를 병합하고, 객체형 skill 항목의 `skillName`/`techStackName` 계열 키도 읽도록 보강했다.
- `lib/data/api_mappers.dart`: 지원서 금액 필드의 DTO 이름 변형(`amount`, `totalAmount`, `expectedAmount`, `wage`, `unitPrice` 등)을 추가로 읽고, 도급 지원서가 총액만 내려주는 경우에도 총 예상 금액을 보존하도록 했다.
- `lib/data/profile_image_picker.dart`: 플랫폼별 프로필 이미지 선택 구현을 조건부 export한다.
- `lib/data/profile_image_picker_web.dart`: Flutter Web에서 이미지 파일 선택창을 열고 선택한 파일 bytes/name을 반환한다.
- `lib/data/profile_image_picker_stub.dart`: 비웹/테스트 환경에서 안전하게 `null`을 반환한다.
- `lib/models/domain_models.dart`: ERD 변경에 맞춰 프로젝트 지원서 공통/상주/도급 상세 모델을 분리하고, 사용자/프로필/프로젝트 지역 필드를 다시 유지한다. D-day 계산은 현재 시각이 아닌 날짜 단위로 정규화한다.
- `lib/models/domain_models.dart`: 도급 지원서 상세에 총 지원 금액 override를 추가해 목록 DTO가 1인당 임금 대신 총액을 내려주는 경우에도 표시 금액이 정확하게 유지되도록 했다.
- `lib/state/app_state.dart`: 클라이언트 하드코딩 더미 데이터와 로컬 생성 fallback을 제거하고, API 호출, 세션 사용자 반영, 로딩/메시지 상태, API 응답 병합 로직만 유지했다. 내 의뢰 프로젝트/내 지원서 목록 누락을 막기 위해 마이페이지 전용 응답에 현재 사용자 id fallback을 적용하고, 프로필 이미지 업로드 메서드를 추가했다. 프로젝트 목록의 프론트 정렬/필터를 제거하고 백엔드 응답 및 페이지 메타데이터를 상태에 저장하도록 변경했다.
- `lib/state/app_state.dart`: 개발자 지원서 단건 조회 메서드를 추가하고, 개발자 지원 목록의 누락 프로젝트 상세를 보강 조회한다. 의뢰자 지원자 목록은 경로의 프로젝트 id와 프로젝트 고용형태를 fallback으로 사용해 목록 필터에서 사라지지 않게 했다.
- `lib/state/app_state.dart`: 프로젝트/지원서 병합 시 축약 응답의 빈 값 또는 fallback 값이 기존 상세 데이터의 기술 태그와 지원 내용을 덮어쓰지 않도록 보존 병합을 추가했다.
- `lib/state/app_state.dart`: 지원 목록 응답의 금액이 비어 있으면 개발자/의뢰자 지원서 단건 API를 추가 조회해 금액 상세를 보강하고, 이후 축약 응답이 0원으로 기존 금액을 덮지 않도록 지원 상세 병합을 세분화했다.
- `lib/pages/login_page.dart`: 로그인 버튼을 `/api/auth/login` 비동기 호출로 연결하고 실패 메시지를 표시한다.
- `lib/pages/project_detail_page.dart`: 프로젝트 상세 정보 페이지 진입 시 단건 API를 호출한다. 개발자 진입 시 내 지원 목록도 함께 새로고침해 `나의 지원서 보기` 버튼을 DB 기준으로 표시한다.
- `lib/pages/project_application_page.dart`: 고용 형태별 지원서 분기와 연락처 검증을 유지하면서 지원서 제출 API를 호출한다. 기존 지원서가 있거나 의뢰자 지원서 상세 route로 진입하면 DB 지원서 값을 입력 컨트롤에 채우고 읽기 전용으로 표시한다.
- `lib/pages/project_detail_page.dart`: `나의 지원서 보기` 이동 시 현재 지원서 id를 `applicationId` 쿼리로 전달한다.
- `lib/pages/project_application_page.dart`: 개발자 지원서 페이지 진입 시 목록 조회 후 현재 지원서 id를 기준으로 단건 지원서 상세 API를 추가 호출해 지원 내용을 채운다.
- `lib/pages/project_list_page.dart`: 진입/필터/정렬/페이지 변경 시 프로젝트 목록 API를 호출하고, 응답의 전체 페이지 수를 기준으로 목록 하단 페이지네이션을 표시한다.
- `lib/pages/project_request_page.dart`: 관련기술, 진행 분류, 예상 킥오프, 예상기간, 미팅 지역 입력을 프로젝트 생성 API payload로 연결한다.
- `lib/pages/my_page.dart`: 개발자/의뢰자 역할별 마이페이지 API 호출, 지원자 목록/지원서 상세 lazy loading, 프로필 수정 API 호출을 연결하고 프로필 이미지 업데이트 파일 선택/업로드를 추가했다. 의뢰자 지원자 상세보기는 읽기 전용 지원서 route로 이동하도록 변경했다.
- `lib/pages/my_page.dart`: 개발자 지원 프로젝트 목록의 금액/기간 표시를 개발자 지원서 값이 아닌 의뢰 프로젝트의 `budget`/`expectedDays` 기준으로 변경했다.
- `lib/pages/my_page.dart`: 개발자 프로필 폼의 `형태`/`경력 연수` 입력을 전용 반응형 row로 묶어 넓은 화면에서는 1:1, 좁은 화면에서는 세로 배치되도록 했다.
- `lib/state/app_state.dart`: `visibleProjects`가 현재 fetch된 프로젝트 목록에서 검색 키워드를 프로젝트 제목과 기술 스택 기준으로 필터링하도록 변경했다.
- `lib/pages/project_list_page.dart`: 프로젝트 목록 표시 데이터를 `state.visibleProjects`로 바꾸고 검색창 입력값이 AppState 검색 키워드와 동기화되도록 했다.
- `lib/widgets/project_card.dart`: 프로젝트 카드를 상세보기 중심으로 리디자인하고 의뢰자 지역 표시를 유지한다.
- `lib/widgets/project_card.dart`: 프로젝트 목록 카드 하단에서 의뢰자 정보와 상세보기 버튼을 `Row`의 `spaceBetween` 구조처럼 양 끝에 배치한다.
- `lib/core/validation/contact_validator.dart`: 지원 내용의 이메일 검출 경계를 보강하고 휴대폰 번호 검출을 `010-1234-5678`, `01012345678` 형식 중심으로 정리했다.
- `lib/widgets/project_summary.dart`: 상세/지원/마이페이지 공통 프로젝트 요약 컴포넌트를 추가하고 미팅 희망 지역 행을 유지한다.
- `lib/widgets/page_frame.dart`: 앱바 아이콘과 텍스트 색상을 주황 테마에 맞추고 공통 API 로딩 바/메시지 배너를 추가했다.
- `test/app_smoke_test.dart`: 앱 이름 변경에 맞춰 스모크 테스트를 갱신했다.
- `test/api_mappers_test.dart`: `recruitDeadline` wrapper 파싱, 중첩 상주 지원서 상세, 의뢰자 지원자 목록의 `projectId` fallback 회귀 테스트를 추가했다.
- `test/api_mappers_test.dart`: 중첩 프로젝트 바깥의 `skills` 보존 파싱과 wrapper 내부 지원서 상세 내용 파싱 회귀 테스트를 추가했다.
- `test/api_mappers_test.dart`: 상주 지원서 `amount` alias와 도급 지원서 `totalAmount` alias 금액 파싱 회귀 테스트를 추가했다.
- `test/contact_validator_test.dart`: 이메일과 휴대폰 번호 직접 연락처 검출 및 unrelated 숫자 미검출 회귀 테스트를 추가했다.
- `test/app_state_test.dart`: 프로젝트 제목과 기술 스택 기준 프론트 검색 필터 회귀 테스트를 추가했다.

## 검증 기록
- `dart format lib test`: 통과
- `flutter analyze`: 통과
- `flutter test`: 통과
- `flutter build web`: 성공
  - Wasm dry run 안내와 `cupertino_icons` 폰트 경고가 출력되지만 빌드는 성공한다.
- 더미 데이터 제거 확인:
  - `lib/`, `test/` 기준 하드코딩 프로젝트/지원서/프로필 seed 및 로컬 생성 fallback 흔적 없음
  - `curl 'http://localhost:8080/api/projects?page=0&size=4'`: 현재 로컬 백엔드 미실행으로 연결 실패
- 지역 필드 롤백 확인:
  - `UserAccount.regionName`, `DeveloperProfile.regionName`, `Project.clientRegionName`, `Project.meetingRegionText` 복구
  - 프로젝트 의뢰서 미팅 지역 입력, 프로젝트 카드 의뢰자 지역 표시, 프로젝트 요약 미팅 희망 지역 행 복구
- 프로필 이미지 업데이트 확인:
  - 업데이트 버튼이 `pickProfileImage()`를 호출하고 선택한 파일을 `/api/developer/profile/image`로 업로드하도록 연결
  - 서버 응답의 프로필 이미지 경로를 API 기본 주소 기준 절대 URL로 정규화하고, 업로드 직후 캐시 무효화 쿼리를 붙여 재조회하도록 연결
  - 현재 로컬 백엔드 미실행으로 실제 업로드 성공 응답은 확인하지 못했다.
- 프로젝트 목록 백엔드 필터/정렬/페이지네이션 확인:
  - `type=OUTSOURCING|ONSITE`, `sort=deadline|budgethigh|budgetlow|lastest`, `page`, `size`를 `/api/projects` 요청에 전달하도록 연결
  - 응답의 `totalPages`, `size`, 현재 페이지 값을 읽어 목록 하단 페이지네이션에 반영
  - `curl 'http://localhost:8080/api/projects?page=0&size=4'`: 현재 로컬 백엔드 미실행으로 연결 실패
- 마이페이지 목록 누락 수정 확인:
  - 의뢰자 프로젝트 응답 파싱 시 `fallbackClientId`로 현재 사용자 id를 보강한다.
  - 개발자 지원서 응답 파싱 시 `fallbackDeveloperId`로 현재 사용자 id를 보강한다.
  - 현재 로컬 백엔드 미실행으로 실제 DB 데이터 렌더링은 확인하지 못했다.
- 지원서 상세/마감일 수정 확인:
  - `test/api_mappers_test.dart`로 `{data: {recruitDeadline}}` wrapper 응답이 오늘 날짜가 아니라 서버 날짜로 들어오는지 확인했다.
  - 개발자 지원서 응답의 중첩 `project`, `developer`, `onsiteApplicationDetail` 값을 지원서 모델에 채우는지 확인했다.
  - 의뢰자 지원자 목록 응답에 `projectId`가 없어도 경로의 프로젝트 id fallback으로 지원자가 해당 프로젝트 목록에 보이는지 확인했다.
  - `flutter analyze`, `flutter test`, `flutter build web` 모두 통과했다.
- 프로젝트 카드/연락처 검증 수정 확인:
  - 프로젝트 목록 카드 하단에서 의뢰자 정보와 상세보기 버튼이 넓은 화면 기준 왼쪽/오른쪽으로 분리되도록 배치했다.
  - `test/contact_validator_test.dart`로 `abc@test.com`, `010-1234-5678`, `01012345678` 검출과 unrelated 숫자 미검출을 확인했다.
  - `dart format lib/widgets/project_card.dart lib/core/validation/contact_validator.dart test/contact_validator_test.dart`: 통과
  - `flutter analyze`: 통과
  - `flutter test`: 통과
- 프로젝트 상세 skills/개발자 지원서 상세 수정 확인:
  - 중첩 `project` 바깥의 `skills`가 `Project.requiredTechStackTags`로 유지되는지 `test/api_mappers_test.dart`로 확인했다.
  - wrapper 내부 지원서 상세 응답의 `applicationContent`와 상주 상세값이 `ProjectApplication`에 채워지는지 확인했다.
  - `dart format lib/data/api_mappers.dart lib/state/app_state.dart lib/app/router.dart lib/pages/project_detail_page.dart lib/pages/project_application_page.dart test/api_mappers_test.dart`: 통과
  - `flutter analyze`: 통과
  - `flutter test`: 통과
- 지원서 예상 금액 0원 표시 수정 확인:
  - 상주 지원서 목록 row의 `amount` alias가 지원 금액으로 표시되는지 `test/api_mappers_test.dart`로 확인했다.
  - 도급 지원서 목록 row의 `totalAmount` alias가 총 예상 금액으로 표시되는지 확인했다.
  - `dart format lib/models/domain_models.dart lib/data/api_mappers.dart lib/state/app_state.dart test/api_mappers_test.dart`: 통과
  - `flutter analyze`: 통과
  - `flutter test`: 통과
- 개발자 지원 프로젝트 목록 표시 수정 확인:
  - 개발자 마이페이지 지원 프로젝트 목록에서 프로젝트명은 유지하고, 금액/지원자 수/과업일수는 프로젝트의 `budget`/`applicantCount`/`expectedDays` 기준으로 표시하도록 변경했다.
  - `dart format lib/pages/my_page.dart`: 통과
  - `flutter analyze`: 통과
  - `flutter test`: 통과
- 개발자 프로필 형태/경력 연수 배치 수정 확인:
  - 개발자 마이페이지 프로필 폼에서 `형태`와 `경력 연수`가 넓은 화면 기준 같은 행에 1:1 비율로 배치되도록 확인했다.
  - `dart format lib/pages/my_page.dart`: 통과
  - `flutter analyze`: 통과
  - `flutter test`: 통과
- 프로젝트 리스트 프론트 검색 활성화 확인:
  - `test/app_state_test.dart`로 현재 fetch된 프로젝트 목록에서 제목/기술 스택 키워드 검색이 적용되는지 확인했다.
  - `dart format lib/state/app_state.dart lib/pages/project_list_page.dart test/app_state_test.dart`: 통과
  - `flutter analyze`: 통과
  - `flutter test`: 통과
- 브라우저 확인:
  - 더미 데이터 제거 후 현재 로컬 백엔드가 실행 중이지 않아 Spring 실데이터 렌더링은 확인하지 못했다.
  - 클라이언트 빌드는 성공하며, 프로젝트/지원서/프로필 목록은 더 이상 클라이언트 seed 없이 API 응답을 기다리는 구조다.

## 확인 필요 사항
- 클라이언트 더미 데이터는 제거했으므로 프로젝트/지원서/프로필 데이터는 Spring API 응답을 기준으로 표시된다.
- 실제 백엔드와 통합할 때는 CORS에서 credential 허용, 세션 쿠키 `SameSite`/도메인 설정, `FREEMOA_API_BASE_URL` 값을 함께 확인해야 한다.
- 프로필 이미지 업로드는 웹 파일 선택창을 사용하므로 브라우저에서만 실제 파일 선택이 열린다.
- 웹 빌드 중 `cupertino_icons` 폰트 관련 경고가 발생하지만 현재 빌드는 성공한다.
