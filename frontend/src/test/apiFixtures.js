// 계약 픽스처 — **실제 API 응답 shape**만 여기 있다 (작업자(AI)_문서/08 C-9).
//
// 왜 이 파일이 있나: 3단계 qa에서 치명 3건이 전부 "lib은 정확한데 실제 응답과의 배선이 틀림"이었다.
// 원인은 테스트가 **손으로 지어낸 평평한 모양**을 픽스처로 썼다는 것이다 —
// 단위 테스트는 전부 초록인데 제품은 첫 화면에서 깨졌다.
//
// 규칙: 화면·배선을 테스트할 때는 이 파일의 픽스처를 쓴다. 여기 있는 모양이 서버 DTO와 다르면
// **픽스처가 틀린 것이다**(서버 DTO가 기준). 새 필드가 생기면 여기부터 고친다.
//
// 대조한 DTO: CourseDTO · VocabularyEntryDTO(SenseDTO·LearnedInDTO) · KanjiListItemDTO·KanjiDetailDTO ·
//             GrammarListItemDTO·GrammarDetailDTO · UnitStudyDTO (2026-08-19)

/**
 * ★ 레벨 표기는 두 가지다 — 섞으면 필터가 조용히 빈 결과를 준다(3단계 qa 치명 ①).
 *  - `levelLabel`: 코스의 **표시 문구**. "JLPT N5" / 입문은 "문자"(N 코드가 아예 없다)
 *  - 자료실 `level` 파라미터·응답 필드: **코드**. "N5" — 근거는 `courseNo`이지 levelLabel이 아니다
 */
export const LEVEL_CODE_BY_COURSE_NO = { 0: "INTRO", 1: "N5", 2: "N4", 3: "N3", 4: "N2", 5: "N1" };

/** 한자 자료실의 레벨 선택지 — INTRO는 데이터가 0건이라 선택지에 없다(작업자(AI)_문서/04 §3-1 표) */
export const KANJI_LEVEL_CODES = ["N5", "N4", "N3", "N2", "N1"];

/**
 * GET /api/courses — courseNo 오름차순 6개.
 * ★ 2026-08-25 정정: 입문·N1이 **개통됐다**(08-21·08-22). 예전 픽스처가 둘을 준비중·유닛 0으로 고정해
 * `entryCourseNo()`가 테스트에서는 N5, 제품에서는 입문을 반환했고 — **실제로 성립하는 분기를 어떤 테스트도 밟지 않았다.**
 * 그것이 "1단계 탈락 시 입문 대신 N5를 추천"하는 결함이 조용히 넘어간 직접 원인이다(08 C-9 위반).
 */
export function coursesFixture() {
  return [
    { id: 1, courseNo: 0, levelCode: "INTRO", levelLabel: "문자", title: "입문", targetAudience: "", goal: "", notice: null, status: "AVAILABLE", unitCount: 10, plannedUnitCount: null, track: "MAIN" },
    { id: 2, courseNo: 1, levelCode: "N5", levelLabel: "JLPT N5", title: "왕초보", targetAudience: "", goal: "", notice: "히라가나를 몰라도 시작할 수 있어요", status: "AVAILABLE", unitCount: 20, plannedUnitCount: null, track: "MAIN" },
    { id: 3, courseNo: 2, levelCode: "N4", levelLabel: "JLPT N4", title: "초급", targetAudience: "", goal: "", notice: null, status: "AVAILABLE", unitCount: 20, plannedUnitCount: null, track: "MAIN" },
    { id: 4, courseNo: 3, levelCode: "N3", levelLabel: "JLPT N3", title: "중급", targetAudience: "", goal: "", notice: null, status: "AVAILABLE", unitCount: 25, plannedUnitCount: null, track: "MAIN" },
    { id: 5, courseNo: 4, levelCode: "N2", levelLabel: "JLPT N2", title: "중상급", targetAudience: "", goal: "", notice: null, status: "AVAILABLE", unitCount: 25, plannedUnitCount: null, track: "MAIN" },
    { id: 6, courseNo: 5, levelCode: "N1", levelLabel: "JLPT N1", title: "고급", targetAudience: "", goal: "", notice: null, status: "AVAILABLE", unitCount: 25, plannedUnitCount: null, track: "MAIN" },
  ];
}

/**
 * GET /api/en/courses — 영어 코스 9개 (작업자(AI)_문서/04 §8-1).
 * **영어는 levelLabel을 화면에 쓰지 않는다** — 코스명이 곧 단계 이름이다(§B-4).
 * 필드는 일본어 코스와 같은 CourseDTO이므로 level_label에도 코드와 같은 값이 들어 있다.
 *
 * 2026-11-26 senior-dev — 106(E6 「한 편으로 말하기」)을 더했다(작업자(AI)_문서/08 C-53). 102~105와 같은 **준비중 모양**이다 —
 * 이 픽스처는 "응답의 shape"이지 오늘의 상태가 아니다(08 C-9). 특정 날의 응답을 기록한 파일
 * (`EnCourse4Opening` · `EnCourse4Completion` · `EnCourse5Opening` · `EnCourse5Completion`)은 그날 없던 106을 **걸러서** 쓴다.
 *
 * 2026-12-09 senior-dev — 107(E7 「빠른 말 따라잡기」)을 더했다(작업자(AI)_문서/08 C-59). 역시 **준비중 모양**이다.
 * 그날 107이 없던 기록 파일(위 넷 + `EnCourse6Opening` · `EnCourse6Completion`)은 107도 **걸러서** 쓴다 — 단언은 그대로다(C-9).
 *
 * 2026-12-10 senior-dev — 108(E8 「긴 글 읽어 내기」)을 더했다(작업자(AI)_문서/08 C-63). 역시 **준비중 모양**이다.
 * 그날 108이 없던 기록 파일(위 여섯 + `EnCourse7Opening` · `EnCourse7Completion`)은 108도 **걸러서** 쓴다(C-9).
 *
 * 2026-12-10 senior-dev — 109(E9 「작은 낱말 바로 쓰기」)를 더했다(작업자(AI)_문서/08 C-67). 역시 **준비중 모양**이다.
 * **코스 수 · 순서 · 코스명을 보는 테스트(`enStart` · `libraryQuery` · `EnStart` · `EnCoursesPage` · `EnLibrary`)는 이 배열에서 기대값을 얻는다** —
 * 코스가 늘면 여기 한 줄이다. 기록 파일은 그날의 마지막 코스 id로 끊는다(`enCoursesOnDay`).
 */
export function enCoursesFixture() {
  return [
    { id: 101, courseNo: 1, levelCode: "E1", levelLabel: "E1", title: "다시 세우기", targetAudience: "", goal: "", notice: null, status: "AVAILABLE", unitCount: 2, plannedUnitCount: null, track: "MAIN" },
    { id: 102, courseNo: 2, levelCode: "E2", levelLabel: "E2", title: "일상 말하기", targetAudience: "", goal: "", notice: null, status: "PREPARING", unitCount: 0, plannedUnitCount: null, track: "MAIN" },
    { id: 103, courseNo: 3, levelCode: "E3", levelLabel: "E3", title: "이어 말하기", targetAudience: "", goal: "", notice: null, status: "PREPARING", unitCount: 0, plannedUnitCount: null, track: "MAIN" },
    { id: 104, courseNo: 4, levelCode: "E4", levelLabel: "E4", title: "뉘앙스", targetAudience: "", goal: "", notice: null, status: "PREPARING", unitCount: 0, plannedUnitCount: null, track: "MAIN" },
    { id: 105, courseNo: 5, levelCode: "E5", levelLabel: "E5", title: "실전과 격식", targetAudience: "", goal: "", notice: null, status: "PREPARING", unitCount: 0, plannedUnitCount: null, track: "MAIN" },
    { id: 106, courseNo: 6, levelCode: "E6", levelLabel: "E6", title: "한 편으로 말하기", targetAudience: "", goal: "", notice: null, status: "PREPARING", unitCount: 0, plannedUnitCount: null, track: "MAIN" },
    { id: 107, courseNo: 7, levelCode: "E7", levelLabel: "E7", title: "빠른 말 따라잡기", targetAudience: "", goal: "", notice: null, status: "PREPARING", unitCount: 0, plannedUnitCount: null, track: "MAIN" },
    { id: 108, courseNo: 8, levelCode: "E8", levelLabel: "E8", title: "긴 글 읽어 내기", targetAudience: "", goal: "", notice: null, status: "PREPARING", unitCount: 0, plannedUnitCount: null, track: "MAIN" },
    { id: 109, courseNo: 9, levelCode: "E9", levelLabel: "E9", title: "작은 낱말 바로 쓰기", targetAudience: "", goal: "", notice: null, status: "PREPARING", unitCount: 0, plannedUnitCount: null, track: "MAIN" },
  ];
}

/**
 * GET /api/en/courses 의 **곁길 두 행** — 「기본 문법」(110 · `EBG`) · 「기본 단어」(111 · `EBV`) (2026-12-21 · 작업자(AI)_문서/04 §8-1-S · 08 C-81).
 * 응답에서는 본 코스 아홉 **뒤에** courseNo 10 · 11로 온다. 곁길 판별의 유일한 근거는 `track: "SIDE"`다 —
 * 화면은 courseNo(10 · 11)나 levelCode(`EB*`)를 해석해 곁길을 가리지 않는다(`isSide`).
 *
 * `enCoursesFixture()`에 섞지 않고 따로 둔 이유: 그 배열에서 기대값을 얻는 기존 테스트(카드 수 · can-do 문장 · 칩)가
 * 곁길이 **없는 날**의 화면을 고정하고 있다(AC-48 「곁길이 열리기 전에는 한 글자도 다르지 않다」). 곁길이 있는 화면은
 * `[...enCoursesFixture(), ...enSideCoursesFixture()]`로 세운다.
 *
 * 기본값은 **15/15 완성 모양**이다(끝 화면 · 완주 배지를 보는 테스트가 많다). 부분 공개를 보는 테스트는 `overrides`로 덮는다.
 * @param {{[id: number]: object}} [overrides] 코스 id → 덮어쓸 필드
 */
export function enSideCoursesFixture(overrides = {}) {
  return [
    {
      id: 110, courseNo: 10, levelCode: "EBG", levelLabel: "EBG", title: "기본 문법",
      targetAudience: "be동사부터 가물가물한 학습자",
      goal: "I am · You are부터 묻고 답하는 짧은 문장까지, 예문을 따라 하며 다시 익힐 수 있어요",
      notice: null, status: "AVAILABLE", unitCount: 15, plannedUnitCount: 15, track: "SIDE",
    },
    {
      id: 111, courseNo: 11, levelCode: "EBV", levelLabel: "EBV", title: "기본 단어",
      targetAudience: "쉬운 단어도 잘 떠오르지 않는 학습자",
      goal: "집 · 음식 · 날짜 · 몸처럼 매일 쓰는 낱말 300개를 장면과 함께 익힐 수 있어요",
      notice: null, status: "AVAILABLE", unitCount: 15, plannedUnitCount: 15, track: "SIDE",
    },
  ].map((course) => ({ ...course, ...overrides[course.id] }));
}

/**
 * **어느 날의** GET /api/en/courses — `lastCourse`(그날의 마지막 코스)까지만 오고, 그 앞 코스는 전부 완성이다(2026-12-10 · 08 C-67).
 * 개통일 · 완성일 기록 파일(`EnCourse9Opening`부터)이 쓴다 — 공용 픽스처에 코스가 더해져도 **그 파일을 고치지 않는다**.
 *
 * @param lastCourse { id, unitCount, plannedUnitCount, notice } — 그날의 마지막 코스 상태
 */
export function enCoursesOnDay(lastCourse) {
  return enCoursesFixture()
    .filter((course) => course.id <= lastCourse.id)
    .map((course) => {
      const units = course.id === 101 ? 15 : 20;
      const finished = { ...course, status: "AVAILABLE", unitCount: units, plannedUnitCount: units, notice: null };
      return course.id === lastCourse.id ? { ...finished, ...lastCourse } : finished;
    });
}

/**
 * GET /api/en/courses/{id} — EnCourseDetailDTO (작업자(AI)_문서/04 §8-1).
 * 일본어 CourseDetailDTO에서 한자 집계 자리가 **표현 집계**다.
 */
export function enCourseDetailFixture(overrides = {}) {
  return {
    id: 101,
    courseNo: 1,
    levelCode: "E1",
    levelLabel: "E1",
    title: "다시 세우기",
    targetAudience: "단어는 아는데 문장이 안 만들어지는 사람",
    goal: "문장 만드는 규칙 다시 세우기",
    // 실제 문구와 같게 둔다 — 안내에 유닛 수를 적지 않는 것이 규칙이다(06 §11-12 ③).
    // 숫자가 든 옛 문구를 픽스처에 남기면 "안내에 숫자가 없다"를 검증할 때 위양성이 난다.
    notice: "앞 유닛부터 순서대로 채우는 중이에요 — 열려 있는 유닛까지는 지금 그대로 학습하면 됩니다",
    description: "학교에서 배운 조각들을 문장 만드는 규칙으로 다시 세웁니다",
    status: "AVAILABLE",
    // 계획 유닛 수(작업자(AI)_문서/04 §2-3-B, 2026-11-14 계약 추가). null = 계획값 없음 = 지금 있는 유닛이 전부.
    // 이 픽스처는 **2유닛짜리 축소본**이라 실제 E1의 15를 적지 않는다 — 적으면 모델하지 않는 상태(부분 공개)를
    // 모든 사용처에 떠넘기게 된다. 부분 공개를 보는 테스트는 자기 페이로드에서 값을 세운다.
    plannedUnitCount: null,
    // 2026-12-21 계약 추가(04 §8-1-S · 08 C-81) — "MAIN" | "SIDE". 곁길 판별의 유일한 근거
    track: "MAIN",
    summary: { unitCount: 2, grammarCount: 5, expressionCount: 14, vocabCount: 32 },
    units: [
      { unitNo: 1, title: "첫 문장 다시 세우기", grammarCount: 3, expressionCount: 7, vocabCount: 16 },
      { unitNo: 2, title: "묻고 답하기", grammarCount: 2, expressionCount: 7, vocabCount: 16 },
    ],
    ...overrides,
  };
}

/**
 * GET /api/en/courses/{id}/units/{n} — EnUnitStudyDTO (작업자(AI)_문서/04 §8-1).
 * **`kanjis` 필드가 없다**(빈 배열이 아니라 부재) — 입문의 `kanjis: []`와 구별되는 지점이다.
 * 문장 필드 이름은 일본어와 같은 `jp`다(계약상 "원문"으로 재정의 — 기술 부채로 남긴 이름).
 *
 * `coursePlannedUnits`(2026-09-21 계약 추가, 작업자(AI)_문서/04 §2-3): 그 코스가 **최종적으로 갖게 될 유닛 수**.
 * null = 계획값 없음 = 지금 있는 유닛이 전부. 부분 공개 중인 코스만 값을 갖는다(E1 = 15).
 */
export function enUnitStudyPayload(overrides = {}) {
  return {
    courseId: 101,
    courseTitle: "다시 세우기",
    // 2026-12-21 계약 추가(04 §8-1 · 08 C-81) — 이 유닛이 속한 코스의 track
    courseTrack: "MAIN",
    unitNo: 1,
    title: "첫 문장 다시 세우기",
    totalUnits: 2,
    coursePlannedUnits: null,
    prevUnitNo: null,
    nextUnitNo: 2,
    nextCourse: null,
    grammars: [
      {
        id: 6001,
        name: "be동사 현재형",
        nameKo: "~이다",
        explanation: "주어에 따라 am·is·are로 갈린다",
        examples: [{ id: 1, jp: "I am a student.", kana: null, meaningKo: "나는 학생이다." }],
        rules: [],
      },
    ],
    dialog: {
      id: 6100,
      title: "아침 인사",
      lines: [
        { id: 1, speaker: "A", jp: "Good morning!", kana: null, meaningKo: "좋은 아침!" },
        { id: 2, speaker: "B", jp: "Morning. Did you sleep well?", kana: null, meaningKo: "안녕. 잘 잤어?" },
      ],
    },
    expressions: [
      {
        id: 6200,
        text: "get up",
        meaningKo: "잠자리에서 일어나다",
        usageNote: "아침에 몸을 일으키는 동작에 쓴다",
        ipa: "/ɡet ʌp/",
        koApprox: "겟 업",
        examples: [{ id: 1, en: "I get up at seven every morning.", meaningKo: "나는 매일 아침 7시에 일어난다." }],
      },
      {
        id: 6201,
        text: "look for",
        meaningKo: "~을 찾다",
        usageNote: null,
        ipa: null,
        koApprox: null,
        examples: [],
      },
    ],
    vocabularies: [
      { id: 6300, entryId: 6300, word: "apple", ipa: "/ˈæpəl/", koApprox: "애플", meaningKo: "사과", partOfSpeech: "NOUN" },
      { id: 6301, entryId: 6301, word: "get", ipa: null, koApprox: null, meaningKo: "얻다·받다", partOfSpeech: "VERB" },
    ],
    review: null,
    // 2026-12-10 — 영어 유닛 응답에만 있는 두 칸(04 §8-1 · 08 C-71 · C-72). 없을 때 값이 이것이다: 글은 null, 문항은 빈 배열
    reading: null,
    questions: [],
    ...overrides,
  };
}

/** 자료실 목록 봉투 — LibraryPageResponse<T> (04 §3-2) */
export function libraryPageFixture(content, overrides = {}) {
  return {
    content,
    page: 0,
    size: content.length,
    totalElements: content.length,
    totalPages: 1,
    totalAll: content.length,
    ...overrides,
  };
}

/**
 * GET /api/library/vocabulary 의 한 행 — ★ **뜻은 평평하지 않다.**
 * 표기+읽기로 병합된 표제어이고 뜻은 `senses[]`, 그 안에 `vocabularyIds[]`·`learnedIn[]`이 **인덱스 정렬**로 들어 있다.
 */
export function vocabularyEntryFixture({ id, word, kana, partOfSpeech = "NOUN", meanings = ["뜻"] }) {
  return {
    id,
    word,
    kana,
    partOfSpeech,
    levels: ["N5"],
    senses: meanings.map((meaningKo, i) => ({
      meaningKo,
      vocabularyIds: [id + i],
      learnedIn: [{ courseId: 2, courseTitle: "왕초보", level: "N5", unitNo: 1, unitTitle: "첫 만남" }],
    })),
  };
}

/** GET /api/library/kanji 의 한 행 — 목록에는 words가 없다(상세에만 있다) */
export function kanjiListItemFixture({ id, letter, meaningKo, onyomi = null, kunyomi = null }) {
  return { id, letter, meaningKo, onyomi, kunyomi, level: "N5" };
}

/** GET /api/library/kanji/{id} — words[]에 **id가 있다**(편집 패널이 그 값으로 PUT을 조립한다) */
export function kanjiDetailFixture({ id, letter, meaningKo, onyomi = null, kunyomi = null, words = [] }) {
  return {
    id, letter, meaningKo, onyomi, kunyomi, level: "N5",
    words: words.map((w, i) => ({ id: id * 10 + i, word: w.word, kana: w.kana ?? null, meaningKo: w.meaningKo })),
    learnedIn: { courseId: 2, courseTitle: "왕초보", level: "N5", unitNo: 1, unitTitle: "첫 만남" },
  };
}

/**
 * GET /api/library/grammar 의 한 행.
 * ★ 2026-09-10부터 **예문이 목록에도 실린다**(작업자(AI)_문서/04 §3-5 · 08 B-12) — 없으면 `[]`이고 `null`이 아니다.
 * 진단의 문장 문항·빈칸 문항이 이 재료를 쓴다.
 */
export function grammarListItemFixture({ id, name, nameKo, hasRules = false, examples = [] }) {
  return {
    id,
    name,
    nameKo,
    level: "N5",
    hasRules,
    examples: examples.map((example, index) => ({
      id: id * 10 + index,
      jp: example.jp,
      kana: example.kana ?? null,
      meaningKo: example.meaningKo,
    })),
  };
}

/** GET /api/library/grammar/{id} — examples[]·rules[]에 id가 있다 */
export function grammarDetailFixture({ id, name, nameKo, explanation = "설명", examples = [], rules = [] }) {
  return {
    id, name, nameKo, explanation, level: "N5",
    examples: examples.map((ex, i) => ({ id: id * 10 + i, jp: ex.jp, kana: ex.kana ?? null, meaningKo: ex.meaningKo })),
    rules: rules.map((r, i) => ({ id: id * 100 + i, groupLabel: r.groupLabel, pattern: r.pattern, exampleBefore: r.exampleBefore, exampleAfter: r.exampleAfter })),
    learnedIn: { courseId: 2, courseTitle: "왕초보", level: "N5", unitNo: 1, unitTitle: "첫 만남" },
  };
}

/** GET /api/en/library/expressions — ExpressionListItemDTO (작업자(AI)_문서/04 §8-2) */
export function expressionListItemFixture({ id, text, meaningKo, ipa = null, koApprox = null, level = "E1" }) {
  return { id, text, meaningKo, ipa, koApprox, level };
}

/** GET /api/en/library/expressions/{id} — ExpressionDetailDTO */
export function expressionDetailFixture({
  id,
  text,
  meaningKo,
  usageNote = null,
  ipa = null,
  koApprox = null,
  level = "E1",
  examples = [],
  learnedIn = { courseId: 101, courseTitle: "다시 세우기", level: "E1", unitNo: 1, unitTitle: "첫 문장 다시 세우기" },
}) {
  return { id, text, meaningKo, usageNote, ipa, koApprox, level, examples, learnedIn };
}

/** GET /api/en/library/vocabulary — 일본어 표제어 DTO와 같은 구조 + ipa·koApprox (작업자(AI)_문서/04 §8-2) */
export function enVocabularyEntryFixture({ id, word, ipa = null, koApprox = null, partOfSpeech = "NOUN", meanings = ["뜻"] }) {
  return {
    id,
    word,
    kana: null,
    ipa,
    koApprox,
    partOfSpeech,
    levels: ["E1"],
    senses: meanings.map((meaningKo, i) => ({
      meaningKo,
      vocabularyIds: [id + i],
      learnedIn: [
        { courseId: 101, courseTitle: "다시 세우기", level: "E1", unitNo: 1, unitTitle: "첫 문장 다시 세우기" },
      ],
    })),
  };
}
