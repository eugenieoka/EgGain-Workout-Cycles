import XCTest
@testable import WorkoutPlanner

final class LocalizationTests: XCTestCase {
    private let allLanguages = AppLanguage.allCases

    // MARK: - Catalog and language resolution

    func testSupportedLanguagesAndFallbackResolution() {
        XCTAssertEqual(
            allLanguages.map(\.rawValue),
            ["en", "ru", "es", "kk", "uk", "pl"]
        )

        for language in allLanguages {
            XCTAssertEqual(
                Localization.resolvedLanguage(
                    preferredLocalizations: [language.rawValue],
                    systemLocale: Locale(identifier: "en_US")
                ),
                language
            )
            XCTAssertEqual(
                Localization.resolvedLanguage(
                    preferredLocalizations: [],
                    systemLocale: Locale(identifier: language.rawValue)
                ),
                language
            )
            XCTAssertEqual(
                Localization.language(for: Locale(identifier: language.rawValue)),
                language
            )
            XCTAssertNotNil(
                Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
                "Missing \(language.rawValue).lproj"
            )
        }

        XCTAssertEqual(
            Localization.resolvedLanguage(
                preferredLocalizations: ["ru-RU"],
                systemLocale: Locale(identifier: "en_US")
            ),
            .ru
        )
        XCTAssertEqual(
            Localization.resolvedLanguage(
                preferredLocalizations: ["fr", "pl-PL"],
                systemLocale: Locale(identifier: "en_US")
            ),
            .pl
        )
        XCTAssertEqual(
            Localization.resolvedLanguage(
                preferredLocalizations: ["de"],
                systemLocale: Locale(identifier: "en_US")
            ),
            .en
        )
        XCTAssertEqual(
            Localization.resolvedLanguage(
                preferredLocalizations: [],
                systemLocale: Locale(identifier: "de_DE")
            ),
            .en
        )
        XCTAssertEqual(
            Localization.string(
                "tab.profiles",
                locale: Locale(identifier: "de")
            ),
            "Profiles"
        )
    }

    func testAllCatalogKeysExistInEveryLocaleBundle() throws {
        let expectedPluralKeys: Set<String> = [
            "age.value",
            "days_per_week.value",
            "frequency.value",
        ]
        var baselineStrings: Set<String>?
        var baselinePlurals: Set<String>?

        for language in allLanguages {
            let lprojPath = try XCTUnwrap(
                Bundle.main.path(forResource: language.rawValue, ofType: "lproj")
            )
            let lprojURL = URL(fileURLWithPath: lprojPath, isDirectory: true)
            let stringsURL = lprojURL.appendingPathComponent("Localizable.strings")
            let pluralsURL = lprojURL.appendingPathComponent("Localizable.stringsdict")

            let strings = try XCTUnwrap(
                NSDictionary(contentsOf: stringsURL) as? [String: String]
            )
            let plurals = try XCTUnwrap(
                NSDictionary(contentsOf: pluralsURL) as? [String: Any]
            )

            XCTAssertEqual(strings.count, 422, language.rawValue)
            XCTAssertEqual(Set(plurals.keys), expectedPluralKeys, language.rawValue)

            for (key, value) in strings {
                XCTAssertFalse(value.isEmpty, "\(language.rawValue): \(key)")
                XCTAssertNotEqual(value, key, "\(language.rawValue): \(key)")
            }
            for (key, rawEntry) in plurals {
                let entry = try XCTUnwrap(rawEntry as? [String: Any], key)
                let format = try XCTUnwrap(
                    entry["NSStringLocalizedFormatKey"] as? String,
                    "\(language.rawValue): \(key)"
                )
                XCTAssertFalse(format.isEmpty)
                let variations = try XCTUnwrap(
                    entry["value"] as? [String: Any],
                    "\(language.rawValue): \(key)"
                )
                for category in ["one", "other"] {
                    let value = try XCTUnwrap(
                        variations[category] as? String,
                        "\(language.rawValue): \(key).\(category)"
                    )
                    XCTAssertFalse(value.isEmpty)
                }
            }

            if baselineStrings == nil {
                baselineStrings = Set(strings.keys)
                baselinePlurals = Set(plurals.keys)
            } else {
                XCTAssertEqual(Set(strings.keys), baselineStrings, language.rawValue)
                XCTAssertEqual(Set(plurals.keys), baselinePlurals, language.rawValue)
            }
        }
    }

    func testRepresentativeStaticTranslationsForAllLocales() {
        let expected: [AppLanguage: (age: String, search: String, save: String, invalidName: String, planSaved: String, media: String)] = [
            .en: ("Age", "Search exercises", "Save", "Enter a profile name.", "The plan is available in the Plans tab.", "Illustrations"),
            .ru: ("Возраст", "Поиск упражнений", "Сохранить", "Введите имя профиля.", "План доступен во вкладке «Планы».", "Иллюстрации"),
            .es: ("Edad", "Buscar ejercicios", "Guardar", "Introduce un nombre de perfil.", "El plan está disponible en la pestaña «Planes».", "Ilustraciones"),
            .kk: ("Жасы", "Жаттығуларды іздеу", "Сақтау", "Профиль атауын енгізіңіз.", "Жоспар «Жоспарлар» қойындысында қолжетімді.", "Суреттер"),
            .uk: ("Вік", "Пошук вправ", "Зберегти", "Введіть ім’я профілю.", "План доступний у вкладці «Плани».", "Ілюстрації"),
            .pl: ("Wiek", "Szukaj ćwiczeń", "Zapisz", "Wprowadź nazwę profilu.", "Plan jest dostępny na karcie „Plany”.", "Ilustracje"),
        ]

        for language in allLanguages {
            let locale = language.locale
            let values = expected[language]!
            XCTAssertEqual(Localization.string("profile.age_field", locale: locale), values.age)
            XCTAssertEqual(Localization.string("catalog.search_prompt", locale: locale), values.search)
            XCTAssertEqual(Localization.string("common.save", locale: locale), values.save)
            XCTAssertEqual(Localization.string("validation.invalid_name", locale: locale), values.invalidName)
            XCTAssertEqual(Localization.string("plan.saved_message", locale: locale), values.planSaved)
            XCTAssertEqual(Localization.string("exercise.media.section_title", locale: locale), values.media)
            XCTAssertEqual(Localization.string("app.title", locale: locale), "EgGain — Workout Cycles")
        }

        XCTAssertEqual(WorkoutStrings.appTitle, "EgGain — Workout Cycles")
        XCTAssertEqual(WorkoutStrings.errorPlanNotFound, Localization.string("error.plan_not_found"))
    }

    // MARK: - Exercise catalog and search

    func testExerciseCatalogCoversAllExercisesInEveryLocale() {
        XCTAssertEqual(ExerciseCatalog.entries.count, 58)
        XCTAssertEqual(Set(ExerciseCatalog.entries.map(\.canonicalName)).count, 58)

        let expectedSquat: [AppLanguage: String] = [
            .en: "Barbell Back Squat",
            .ru: "Приседания со штангой",
            .es: "Sentadilla trasera con barra",
            .kk: "Штангамен арқаға отырып тұру",
            .uk: "Присідання зі штангою",
            .pl: "Przysiad ze sztangą na plecach",
        ]
        let expectedSquatAlias: [AppLanguage: String] = [
            .en: "barbell back squat",
            .ru: "присед",
            .es: "sentadilla trasera con barra espalda",
            .kk: "штанга арқа отырыс",
            .uk: "штанга спина",
            .pl: "sztanga plecy",
        ]

        for language in allLanguages {
            let locale = language.locale
            let names = ExerciseCatalog.entries.map { $0.name(locale: locale) }
            let aliases = ExerciseCatalog.entries.map { $0.aliases(locale: locale) }

            XCTAssertEqual(names.count, 58)
            XCTAssertEqual(Set(names).count, 58, language.rawValue)
            XCTAssertTrue(
                names.allSatisfy { !$0.isEmpty && !$0.hasPrefix("exercise.") },
                language.rawValue
            )
            XCTAssertTrue(
                aliases.allSatisfy { !$0.isEmpty && !$0.hasPrefix("exercise.") },
                language.rawValue
            )
            XCTAssertEqual(
                ExerciseCatalog.localizedName(for: "Barbell Back Squat", locale: locale),
                expectedSquat[language]
            )
            XCTAssertTrue(
                ExerciseCatalog.aliases(for: "Barbell Back Squat", locale: locale)
                    .contains(expectedSquatAlias[language]!)
            )
        }

        let en = Locale(identifier: "en")
        XCTAssertEqual(
            ExerciseCatalog.localizedName(for: "World's Greatest Stretch", locale: en),
            "World's Greatest Stretch"
        )
        XCTAssertEqual(
            ExerciseCatalog.localizedName(for: "Unknown Exercise", locale: en),
            "Unknown Exercise"
        )
        XCTAssertEqual(ExerciseCatalog.aliases(for: "Unknown Exercise", locale: en), "")
        XCTAssertEqual(ExerciseCatalog.normalize("  ЖИМ   Лёжа  "), "жим лежа")
        XCTAssertEqual(
            ExerciseCatalog.normalize("Wyciskanie sztangi na ławce płaskiej"),
            "wyciskanie sztangi na lawce plaskiej"
        )
        XCTAssertEqual(ExerciseCatalog.normalize("90/90 Hold"), "90 90 hold")
    }

    func testExerciseSearchMatchesLocalizedNamesAndAliasesAcrossAllLanguages() {
        let queries: [(String, [AppLanguage: [String]])] = [
            ("Bench Press", [
                .en: ["bench press", "BENCH"],
                .ru: ["жим лёжа", "ЖИМ ЛЕЖА", "грудь"],
                .es: ["press de banca", "PRESS DE BANCA"],
                .kk: ["жатқан жим", "орындық"],
                .uk: ["жим лежачи", "лава"],
                .pl: ["wyciskanie sztangi na ławce płaskiej", "wyciskanie sztangi na lawce plaskiej", "ławka", "lawka", "wyciskanie sztangi"],
            ]),
            ("Barbell Back Squat", [
                .en: ["barbell back squat", "squat"],
                .ru: ["приседания со штангой", "присед"],
                .es: ["sentadilla trasera con barra", "espalda"],
                .kk: ["штангамен арқаға отырып тұру", "арқа", "отырыс"],
                .uk: ["присідання зі штангою", "штанга"],
                .pl: ["przysiad ze sztangą na plecach", "sztanga", "plecy"],
            ]),
            ("Treadmill Run", [
                .en: ["treadmill run", "TREADMILL"],
                .ru: ["бег на дорожке", "бег"],
                .es: ["carrera en cinta"],
                .kk: ["жүгіру жолында жүгіру", "жүгіру"],
                .uk: ["біг на доріжці", "біг"],
                .pl: ["bieg na bieżni", "biezni"],
            ]),
            ("World's Greatest Stretch", [
                .en: ["world's greatest stretch", "WORLD'S GREATEST STRETCH"],
                .ru: ["лучшая растяжка", "скручивание"],
                .es: ["mejor estiramiento del mundo"],
                .kk: ["әлемдегі ең жақсы созылу"],
                .uk: ["найкраща розтяжка"],
                .pl: ["najlepsze rozciąganie świata", "najlepsze rozciaganie swiata"],
            ]),
            ("90/90 Hold", [
                .en: ["90/90 hold", "90 90"],
                .ru: ["удержание 90/90"],
                .es: ["retención 90/90"],
                .kk: ["90/90 ұстау"],
                .uk: ["утримання 90/90"],
                .pl: ["przytrzymanie 90/90"],
            ]),
        ]

        for (canonical, byLanguage) in queries {
            for language in allLanguages {
                let locale = language.locale
                let localizedName = ExerciseCatalog.localizedName(for: canonical, locale: locale)
                XCTAssertTrue(
                    ExerciseCatalog.matches(canonicalName: canonical, query: localizedName),
                    "\(canonical) name in \(language.rawValue)"
                )
                for query in byLanguage[language] ?? [] {
                    XCTAssertTrue(
                        ExerciseCatalog.matches(canonicalName: canonical, query: query),
                        "\(canonical) query '\(query)' in \(language.rawValue)"
                    )
                }
            }
        }

        XCTAssertTrue(ExerciseCatalog.matches(canonicalName: "Bench Press", query: ""))
        for negative in ["становая", "sentadilla", "przysiad", "turecki"] {
            XCTAssertFalse(
                ExerciseCatalog.matches(canonicalName: "Bench Press", query: negative),
                negative
            )
        }

        let bench = makeExercise(name: "Bench Press")
        var filter = ExerciseFilter()
        filter.nameContains = "жатқан жим"
        XCTAssertTrue(filter.matches(bench))
        filter.nameContains = "wyciskanie"
        XCTAssertTrue(filter.matches(bench))
        filter.nameContains = "становая"
        XCTAssertFalse(filter.matches(bench))
    }

    // MARK: - Day localization

    func testDayLocalizationForAllLocales() {
        let dayNames: [AppLanguage: [String]] = [
            .en: ["Full Body", "Upper", "Lower", "Push", "Pull", "Legs"],
            .ru: ["Всё тело", "Верх тела", "Низ тела", "Жим", "Тяга", "Ноги"],
            .es: ["Cuerpo completo", "Tren superior", "Tren inferior", "Empuje", "Tracción", "Piernas"],
            .kk: ["Бүкіл дене", "Дененің жоғарғы бөлігі", "Дененің төменгі бөлігі", "Итеру", "Тарту", "Аяқтар"],
            .uk: ["Все тіло", "Верх тіла", "Низ тіла", "Жим", "Тяга", "Ноги"],
            .pl: ["Całe ciało", "Górna część ciała", "Dolna część ciała", "Pchanie", "Ciągnięcie", "Nogi"],
        ]
        let suffixA: [AppLanguage: String] = [
            .en: "A", .ru: "А", .es: "A", .kk: "А", .uk: "А", .pl: "A",
        ]
        let suffixB: [AppLanguage: String] = [
            .en: "B", .ru: "Б", .es: "B", .kk: "Б", .uk: "Б", .pl: "B",
        ]
        let suffixC: [AppLanguage: String] = [
            .en: "C", .ru: "В", .es: "C", .kk: "В", .uk: "В", .pl: "C",
        ]
        let canonicalDayNames = ["Full Body", "Upper", "Lower", "Push", "Pull", "Legs"]

        for language in allLanguages {
            let locale = language.locale
            let names = dayNames[language]!
            for (index, canonical) in canonicalDayNames.enumerated() {
                XCTAssertEqual(
                    DayLocalization.localizedName(canonical, locale: locale),
                    names[index],
                    "\(canonical) in \(language.rawValue)"
                )
            }
            XCTAssertEqual(
                DayLocalization.localizedName("Full Body A", locale: locale),
                names[0] + " " + suffixA[language]!
            )
            XCTAssertEqual(
                DayLocalization.localizedName("Full Body B", locale: locale),
                names[0] + " " + suffixB[language]!
            )
            XCTAssertEqual(
                DayLocalization.localizedName("Full Body C", locale: locale),
                names[0] + " " + suffixC[language]!
            )
            XCTAssertEqual(
                DayLocalization.localizedName("Upper A", locale: locale),
                names[1] + " " + suffixA[language]!
            )
            XCTAssertEqual(
                DayLocalization.localizedName("Lower B", locale: locale),
                names[2] + " " + suffixB[language]!
            )
            XCTAssertEqual(
                DayLocalization.localizedName("Push C", locale: locale),
                names[3] + " " + suffixC[language]!
            )
            XCTAssertEqual(
                DayLocalization.localizedName("Pull A", locale: locale),
                names[4] + " " + suffixA[language]!
            )
            XCTAssertEqual(
                DayLocalization.localizedName("Legs C", locale: locale),
                names[5] + " " + suffixC[language]!
            )
            XCTAssertEqual(
                DayLocalization.localizedName("Unknown A", locale: locale),
                "Unknown A"
            )
            XCTAssertEqual(DayLocalization.localizedName("", locale: locale), "")
        }
    }

    func testWarmupAndCooldownForAllLocales() {
        let titles: [AppLanguage: (warmup: String, cooldown: String)] = [
            .en: ("Warm-up (recommended)", "Cool-down (recommended)"),
            .ru: ("Разминка (рекомендация)", "Заминка (рекомендация)"),
            .es: ("Calentamiento (recomendado)", "Enfriamiento (recomendado)"),
            .kk: ("Қыздыру (ұсыныс)", "Салқындату (ұсыныс)"),
            .uk: ("Розминка (рекомендація)", "Заминка (рекомендація)"),
            .pl: ("Rozgrzewka (zalecenie)", "Schłodzenie (zalecenie)"),
        ]
        let warmupUpper: [AppLanguage: [String]] = [
            .en: [
                "5–10 minutes of light cardio.",
                "Dynamic mobility: shoulders, chest, back, and elbows.",
                "1–2 sets of the first exercise with light weight.",
            ],
            .ru: [
                "5–10 минут лёгкого кардио.",
                "Динамическая мобилизация: плечи, грудь, спина и локти.",
                "1–2 подхода первого упражнения с лёгкой нагрузкой.",
            ],
            .es: [
                "5–10 minutos de cardio suave.",
                "Movilidad dinámica: hombros, pecho, espalda y codos.",
                "1–2 series del primer ejercicio con carga ligera.",
            ],
            .kk: [
                "5–10 минут жеңіл кардио.",
                "Динамикалық мобилизация: иықтар, кеуде, арқа және шынтақтар.",
                "Бірінші жаттығудың 1–2 сетін жеңіл салмақпен орындау.",
            ],
            .uk: [
                "5–10 хвилин легкого кардіо.",
                "Динамічна мобілізація: плечі, груди, спина та лікті.",
                "1–2 підходи першої вправи з легким навантаженням.",
            ],
            .pl: [
                "5–10 minut lekkiego cardio.",
                "Mobilizacja dynamiczna: barki, klatka piersiowa, plecy i łokcie.",
                "1–2 serie pierwszego ćwiczenia z lekkim obciążeniem.",
            ],
        ]
        let cooldownPull: [AppLanguage: [String]] = [
            .en: [
                "5–10 minutes of light cardio.",
                "Static stretching: back, lats, biceps, and forearms.",
            ],
            .ru: [
                "5–10 минут лёгкого кардио.",
                "Статическая растяжка: спина, широчайшие, бицепсы и предплечья.",
            ],
            .es: [
                "5–10 minutos de cardio suave.",
                "Estiramiento estático: espalda, dorsales, bíceps y antebrazos.",
            ],
            .kk: [
                "5–10 минут жеңіл кардио.",
                "Статикалық созылу: арқа, кең арқа бұлшықеттері, бицепс және білек бұлшықеттері.",
            ],
            .uk: [
                "5–10 хвилин легкого кардіо.",
                "Статична розтяжка: спина, найширші, біцепси та передпліччя.",
            ],
            .pl: [
                "5–10 minut lekkiego cardio.",
                "Rozciąganie statyczne: plecy, najszersze, biceps i przedramiona.",
            ],
        ]
        let mobilityGeneral: [AppLanguage: String] = [
            .en: "shoulders, back, hips, and ankles",
            .ru: "плечи, спина, бёдра и голеностопы",
            .es: "hombros, espalda, caderas y tobillos",
            .kk: "иықтар, арқа, жамбас және тобықтар",
            .uk: "плечі, спина, стегна й гомілковостопні суглоби",
            .pl: "barki, plecy, biodra i kostki",
        ]
        let stretchGeneral: [AppLanguage: String] = [
            .en: "major muscle groups",
            .ru: "основные группы мышц",
            .es: "grupos musculares principales",
            .kk: "негізгі бұлшықет топтары",
            .uk: "основні групи м’язів",
            .pl: "główne grupy mięśniowe",
        ]

        for language in allLanguages {
            let locale = language.locale
            XCTAssertEqual(
                Localization.string("day.warmup.title", locale: locale),
                titles[language]!.warmup
            )
            XCTAssertEqual(
                Localization.string("day.cooldown.title", locale: locale),
                titles[language]!.cooldown
            )
            XCTAssertEqual(
                DayLocalization.warmupItems(for: "Upper A", locale: locale),
                warmupUpper[language]
            )
            XCTAssertEqual(
                DayLocalization.cooldownItems(for: "Pull B", locale: locale),
                cooldownPull[language]
            )
            XCTAssertEqual(
                DayLocalization.mobilityAreas(for: "Unknown", locale: locale),
                mobilityGeneral[language]
            )
            XCTAssertEqual(
                DayLocalization.stretchAreas(for: "Unknown", locale: locale),
                stretchGeneral[language]
            )
        }

        XCTAssertEqual(DayLocalization.warmupTitle, Localization.string("day.warmup.title"))
        XCTAssertEqual(DayLocalization.cooldownTitle, Localization.string("day.cooldown.title"))
    }

    // MARK: - Labels and masks

    func testEnumAndMaskLabelsMapToLocalizedKeys() {
        let en = Locale(identifier: "en")
        XCTAssertEqual(WorkoutStrings.genderLabel(.male, locale: en), "male")
        XCTAssertEqual(WorkoutStrings.goalLabel(.hypertrophy, locale: Locale(identifier: "ru")), "гипертрофия")
        XCTAssertEqual(WorkoutStrings.equipmentLabel([], locale: Locale(identifier: "pl")), "bez sprzętu")
        XCTAssertEqual(WorkoutStrings.healthConstraintLabel([], locale: Locale(identifier: "es")), "ninguna")
        XCTAssertEqual(WorkoutStrings.muscleGroupLabel(.coreLowerBack, locale: Locale(identifier: "uk")), "поперек")
        XCTAssertEqual(
            WorkoutStrings.equipmentListLabel([.barbell, .bench], locale: Locale(identifier: "kk")),
            "штанга, орындық"
        )
        XCTAssertEqual(
            WorkoutStrings.healthConstraintListLabel([.kneePain, .lowerBackPain], locale: Locale(identifier: "de")),
            "lower back, knees"
        )
        XCTAssertEqual(WorkoutStrings.equipmentLabel([], locale: en), "no equipment")
        XCTAssertEqual(WorkoutStrings.healthConstraintLabel([], locale: en), "none")
        XCTAssertEqual(WorkoutStrings.muscleGroupLabel(.coreLowerBack, locale: en), "lower back")

        let genderKeys = ["gender.male", "gender.female", "gender.other"]
        let levelKeys = ["level.novice", "level.intermediate", "level.advanced"]
        let goalKeys = ["goal.strength", "goal.hypertrophy", "goal.weight_loss", "goal.maintenance"]
        let structureKeys = ["structure.compound", "structure.isolation"]
        let kindKeys = ["kind.resistance", "kind.olympic", "kind.cardio", "kind.mobility"]
        let measurementKeys = ["measurement.reps", "measurement.duration"]
        let purposeKeys = [
            "purpose.main", "purpose.accessory", "purpose.corrective",
            "purpose.conditioning", "purpose.warmup",
        ]
        let movementKeys = [
            "movement.squat", "movement.hinge", "movement.lunge",
            "movement.push_horizontal", "movement.push_vertical",
            "movement.pull_horizontal", "movement.pull_vertical",
            "movement.carry", "movement.rotation", "movement.other",
        ]
        let focusKeys = [
            "focus.none", "focus.chest", "focus.back", "focus.legs",
            "focus.shoulders", "focus.arms", "focus.core",
        ]
        let equipmentKeys = [
            "equipment.barbell", "equipment.dumbbells", "equipment.power_rack",
            "equipment.cable_machine", "equipment.machines", "equipment.pull_up_bar",
            "equipment.dip_station", "equipment.bands", "equipment.kettlebells",
            "equipment.cardio_machines", "equipment.bench",
        ]
        let healthKeys = [
            "health.lower_back_pain", "health.knee_pain", "health.shoulder_impingement",
            "health.elbow_tendinopathy", "health.wrist_pain", "health.hip_impingement",
            "health.cardiovascular_issue", "health.hernia", "health.custom",
        ]
        let muscleKeys = [
            "muscle.upper_chest", "muscle.lower_chest", "muscle.lats", "muscle.traps",
            "muscle.rhomboids", "muscle.quads", "muscle.glutes", "muscle.hamstrings",
            "muscle.calves", "muscle.front_delts", "muscle.side_delts", "muscle.rear_delts",
            "muscle.biceps", "muscle.triceps", "muscle.forearms", "muscle.abs",
            "muscle.obliques", "muscle.lower_back",
        ]

        for language in allLanguages {
            let locale = language.locale
            for (index, gender) in Gender.allCases.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.genderLabel(gender, locale: locale),
                    Localization.string(genderKeys[index], locale: locale)
                )
            }
            for (index, level) in ExperienceLevel.allCases.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.levelLabel(level, locale: locale),
                    Localization.string(levelKeys[index], locale: locale)
                )
            }
            for (index, goal) in TrainingGoal.allCases.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.goalLabel(goal, locale: locale),
                    Localization.string(goalKeys[index], locale: locale)
                )
            }
            for frequency in TrainingFrequency.allCases {
                XCTAssertEqual(
                    WorkoutStrings.frequencyLabel(frequency, locale: locale),
                    Localization.formatted(
                        "frequency.value",
                        locale: locale,
                        arguments: [frequency.days]
                    )
                )
            }
            for (index, structure) in ExerciseStructure.allCases.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.structureLabel(structure, locale: locale),
                    Localization.string(structureKeys[index], locale: locale)
                )
            }
            for (index, kind) in ExerciseKind.allCases.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.kindLabel(kind, locale: locale),
                    Localization.string(kindKeys[index], locale: locale)
                )
            }
            for (index, measurement) in ExerciseMeasurement.allCases.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.measurementLabel(measurement, locale: locale),
                    Localization.string(measurementKeys[index], locale: locale)
                )
            }
            for (index, purpose) in PurposeType.allCases.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.purposeLabel(purpose, locale: locale),
                    Localization.string(purposeKeys[index], locale: locale)
                )
            }
            for (index, pattern) in MovementPattern.allCases.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.movementPatternLabel(pattern, locale: locale),
                    Localization.string(movementKeys[index], locale: locale)
                )
            }
            for (index, focus) in SpecializationFocus.allCases.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.focusLabel(focus, locale: locale),
                    Localization.string(focusKeys[index], locale: locale)
                )
            }
            XCTAssertEqual(
                WorkoutStrings.planStatusLabel(true, locale: locale),
                Localization.string("plan.active", locale: locale)
            )
            XCTAssertEqual(
                WorkoutStrings.planStatusLabel(false, locale: locale),
                Localization.string("plan.inactive", locale: locale)
            )
            XCTAssertEqual(
                WorkoutStrings.equipmentLabel([], locale: locale),
                Localization.string("equipment.none", locale: locale)
            )
            for (index, equipment) in Equipment.allCases.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.equipmentLabel(equipment, locale: locale),
                    Localization.string(equipmentKeys[index], locale: locale)
                )
            }
            XCTAssertEqual(
                WorkoutStrings.equipmentListLabel(.all, locale: locale),
                equipmentKeys
                    .map { Localization.string($0, locale: locale) }
                    .joined(separator: ", ")
            )
            XCTAssertEqual(
                WorkoutStrings.healthConstraintLabel([], locale: locale),
                Localization.string("health.none", locale: locale)
            )
            for (index, constraint) in HealthConstraint.all.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.healthConstraintLabel(constraint, locale: locale),
                    Localization.string(healthKeys[index], locale: locale)
                )
            }
            XCTAssertEqual(
                WorkoutStrings.healthConstraintListLabel(.init(rawValue: 0x3FE), locale: locale),
                healthKeys
                    .map { Localization.string($0, locale: locale) }
                    .joined(separator: ", ")
            )
            for (index, muscle) in MuscleGroup.allCases.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.muscleGroupLabel(muscle, locale: locale),
                    Localization.string(muscleKeys[index], locale: locale)
                )
            }
        }
    }

    // MARK: - Plurals and formatting

    func testAgePluralCategoriesForAllLocales() {
        let expectations: [AppLanguage: [(Int, String)]] = [
            .en: [(1, "1 year"), (2, "2 years"), (11, "11 years"), (21, "21 years")],
            .ru: [
                (1, "1 год"), (2, "2 года"), (5, "5 лет"), (11, "11 лет"),
                (21, "21 год"), (22, "22 года"), (25, "25 лет"), (111, "111 лет"),
                (112, "112 лет"), (121, "121 год"),
            ],
            .es: [(1, "1 año"), (2, "2 años"), (21, "21 años")],
            .kk: [(1, "1 жас"), (2, "2 жас"), (21, "21 жас")],
            .uk: [
                (1, "1 рік"), (2, "2 роки"), (5, "5 років"), (11, "11 років"),
                (21, "21 рік"), (22, "22 роки"), (25, "25 років"),
            ],
            .pl: [
                (1, "1 rok"), (2, "2 lata"), (5, "5 lat"), (11, "11 lat"),
                (21, "21 lat"), (22, "22 lata"), (25, "25 lat"),
            ],
        ]

        for language in allLanguages {
            let locale = language.locale
            for (years, expected) in expectations[language]! {
                XCTAssertEqual(
                    WorkoutStrings.ageLabel(years, locale: locale),
                    expected,
                    "\(years) in \(language.rawValue)"
                )
            }
        }
    }

    func testDaysPerWeekAndFrequencyPluralsForAllLocales() {
        let daysExpectations: [AppLanguage: [(Int, String)]] = [
            .en: [(1, "1 day per week"), (2, "2 days per week"), (11, "11 days per week")],
            .ru: [
                (1, "1 день в неделю"), (2, "2 дня в неделю"), (5, "5 дней в неделю"),
                (11, "11 дней в неделю"), (21, "21 день в неделю"), (22, "22 дня в неделю"),
            ],
            .es: [(1, "1 día por semana"), (2, "2 días por semana")],
            .kk: [(1, "аптасына 1 күн"), (2, "аптасына 2 күн"), (5, "аптасына 5 күн")],
            .uk: [
                (1, "1 день на тиждень"), (2, "2 дні на тиждень"),
                (5, "5 днів на тиждень"), (11, "11 днів на тиждень"),
                (21, "21 день на тиждень"), (22, "22 дні на тиждень"),
            ],
            .pl: [
                (1, "1 dzień w tygodniu"), (2, "2 dni w tygodniu"),
                (5, "5 dni w tygodniu"), (11, "11 dni w tygodniu"),
                (21, "21 dni w tygodniu"), (22, "22 dni w tygodniu"),
            ],
        ]
        let frequencyExpectations: [AppLanguage: [String]] = [
            .en: ["2 times a week", "3 times a week", "4 times a week", "5 times a week", "6 times a week"],
            .ru: ["2 раза в неделю", "3 раза в неделю", "4 раза в неделю", "5 раз в неделю", "6 раз в неделю"],
            .es: ["2 veces por semana", "3 veces por semana", "4 veces por semana", "5 veces por semana", "6 veces por semana"],
            .kk: ["аптасына 2 рет", "аптасына 3 рет", "аптасына 4 рет", "аптасына 5 рет", "аптасына 6 рет"],
            .uk: ["2 рази на тиждень", "3 рази на тиждень", "4 рази на тиждень", "5 разів на тиждень", "6 разів на тиждень"],
            .pl: ["2 razy w tygodniu", "3 razy w tygodniu", "4 razy w tygodniu", "5 razy w tygodniu", "6 razy w tygodniu"],
        ]

        for language in allLanguages {
            let locale = language.locale
            for (days, expected) in daysExpectations[language]! {
                XCTAssertEqual(
                    WorkoutFormat.daysPerWeek(days, locale: locale),
                    expected,
                    "\(days) in \(language.rawValue)"
                )
            }
            for (index, frequency) in TrainingFrequency.allCases.enumerated() {
                XCTAssertEqual(
                    WorkoutStrings.frequencyLabel(frequency, locale: locale),
                    frequencyExpectations[language]![index],
                    "\(frequency.days) in \(language.rawValue)"
                )
            }
        }
    }

    func testWorkoutFormattingForAllLocales() {
        let weights: [AppLanguage: String] = [
            .en: "85 kg", .ru: "85 кг", .es: "85 kg",
            .kk: "85 кг", .uk: "85 кг", .pl: "85 kg",
        ]
        let heights: [AppLanguage: String] = [
            .en: "175 cm", .ru: "175 см", .es: "175 cm",
            .kk: "175 см", .uk: "175 см", .pl: "175 cm",
        ]
        let calories: [AppLanguage: String] = [
            .en: "950 kcal", .ru: "950 ккал", .es: "950 kcal",
            .kk: "950 ккал", .uk: "950 ккал", .pl: "950 kcal",
        ]
        let months: [AppLanguage: String] = [
            .en: "12 mo", .ru: "12 мес", .es: "12 mes",
            .kk: "12 ай", .uk: "12 міс", .pl: "12 mies.",
        ]
        let minutes: [AppLanguage: String] = [
            .en: "90 min", .ru: "90 мин", .es: "90 min",
            .kk: "90 мин", .uk: "90 хв", .pl: "90 min",
        ]
        let seconds: [AppLanguage: String] = [
            .en: "90 sec", .ru: "90 сек", .es: "90 s",
            .kk: "90 с", .uk: "90 с", .pl: "90 s",
        ]
        let prescriptionsReps: [AppLanguage: String] = [
            .en: "4 × 5 · rest 270 sec",
            .ru: "4 × 5 · отдых 270 сек",
            .es: "4 × 5 · descanso 270 s",
            .kk: "4 × 5 · демалыс 270 с",
            .uk: "4 × 5 · відпочинок 270 с",
            .pl: "4 × 5 · przerwa 270 s",
        ]
        let prescriptionsDuration: [AppLanguage: String] = [
            .en: "3 × 45 sec · rest 60 sec",
            .ru: "3 × 45 сек · отдых 60 сек",
            .es: "3 × 45 s · descanso 60 s",
            .kk: "3 × 45 с · демалыс 60 с",
            .uk: "3 × 45 с · відпочинок 60 с",
            .pl: "3 × 45 s · przerwa 60 s",
        ]
        let approximateWeights: [AppLanguage: String] = [
            .en: "weight ≈ 85 kg",
            .ru: "вес ≈ 85 кг",
            .es: "peso ≈ 85 kg",
            .kk: "салмақ ≈ 85 кг",
            .uk: "вага ≈ 85 кг",
            .pl: "waga ≈ 85 kg",
        ]

        for language in allLanguages {
            let locale = language.locale
            XCTAssertEqual(WorkoutFormat.weightKg(85, locale: locale), weights[language])
            XCTAssertEqual(WorkoutFormat.heightCm(175, locale: locale), heights[language])
            XCTAssertEqual(WorkoutFormat.kcal(950, locale: locale), calories[language])
            XCTAssertEqual(WorkoutFormat.months(12, locale: locale), months[language])
            XCTAssertEqual(WorkoutFormat.minutes(90, locale: locale), minutes[language])
            XCTAssertEqual(WorkoutFormat.seconds(90, locale: locale), seconds[language])
            XCTAssertEqual(WorkoutFormat.difficulty(4, locale: locale), "4/5")
            XCTAssertEqual(
                WorkoutFormat.prescription(sets: 4, reps: 5, restSec: 270, locale: locale),
                prescriptionsReps[language]
            )
            XCTAssertEqual(
                WorkoutFormat.prescription(sets: 3, durationSec: 45, restSec: 60, locale: locale),
                prescriptionsDuration[language]
            )
            XCTAssertEqual(
                WorkoutFormat.approximateWeight(85, locale: locale),
                approximateWeights[language]
            )
        }

        XCTAssertEqual(WorkoutFormat.number(62.5, locale: Locale(identifier: "en")), "62.5")
        XCTAssertEqual(WorkoutFormat.number(62.5, locale: Locale(identifier: "ru")), "62,5")
        XCTAssertEqual(WorkoutFormat.percent(22.5, locale: Locale(identifier: "en")), "22.5%")
        XCTAssertEqual(WorkoutFormat.percent(22.5, locale: Locale(identifier: "ru")), "22,5%")
    }

    // MARK: - Media, features, plan labels, errors

    func testExerciseMediaAndAccessibilityLabelsForAllLocales() {
        let captions: [AppLanguage: (section: String, start: String, peak: String, main: String)] = [
            .en: ("Illustrations", "Starting position", "End position", "Technique"),
            .ru: ("Иллюстрации", "Исходное положение", "Конечная позиция", "Техника выполнения"),
            .es: ("Ilustraciones", "Posición inicial", "Posición final", "Técnica"),
            .kk: ("Суреттер", "Бастапқы қалпы", "Соңғы қалпы", "Орындау техникасы"),
            .uk: ("Ілюстрації", "Початкове положення", "Кінцеве положення", "Техніка виконання"),
            .pl: ("Ilustracje", "Pozycja początkowa", "Pozycja końcowa", "Technika"),
        ]

        for language in allLanguages {
            let locale = language.locale
            let expected = captions[language]!
            let exerciseName = ExerciseCatalog.localizedName(
                for: "Barbell Back Squat",
                locale: locale
            )
            XCTAssertEqual(
                Localization.string("exercise.media.section_title", locale: locale),
                expected.section
            )
            XCTAssertEqual(
                WorkoutStrings.exerciseMediaCaption(for: .start, locale: locale),
                expected.start
            )
            XCTAssertEqual(
                WorkoutStrings.exerciseMediaCaption(for: .peak, locale: locale),
                expected.peak
            )
            XCTAssertEqual(
                WorkoutStrings.exerciseMediaCaption(for: .main, locale: locale),
                expected.main
            )
            XCTAssertEqual(
                WorkoutStrings.exerciseMediaAccessibilityLabel(
                    exerciseName: exerciseName,
                    phase: .start,
                    locale: locale
                ),
                "\(exerciseName): \(expected.start.lowercased(with: locale))"
            )
            XCTAssertEqual(
                WorkoutStrings.exerciseMediaAccessibilityLabel(
                    exerciseName: exerciseName,
                    phase: .main,
                    locale: locale
                ),
                "\(exerciseName): \(expected.main.lowercased(with: locale))"
            )
        }
    }

    func testExerciseFeaturesAndProfileHealthLabelsForAllLocales() {
        let featureKeys = [
            "exercise.features.powerlifting",
            "exercise.features.axial_loading",
            "exercise.features.spinal_flexion",
            "exercise.features.overhead_motion",
            "exercise.features.deep_knee_flexion",
            "exercise.features.unilateral",
        ]
        let healthKeys = [
            "health.lower_back_pain",
            "health.knee_pain",
            "health.avoid_axial_loading",
            "health.avoid_deep_knee_flexion",
            "health.prefer_unilateral",
        ]
        let allFeatures = makeExercise(
            name: "Barbell Back Squat",
            isPowerliftingLift: true,
            hasAxialLoading: true,
            hasSpinalFlexion: true,
            hasOverheadMotion: true,
            hasDeepKneeFlexion: true,
            isUnilateral: true
        )
        let constrainedProfile = makeProfile(
            healthConstraints: [.lowerBackPain, .kneePain],
            avoidAxialLoading: true,
            avoidSpinalFlexion: false,
            avoidOverheadMotion: false,
            avoidDeepKneeFlexion: true,
            preferUnilateral: true
        )
        let emptyProfile = makeProfile(
            healthConstraints: [],
            avoidAxialLoading: false,
            avoidSpinalFlexion: false,
            avoidOverheadMotion: false,
            avoidDeepKneeFlexion: false,
            preferUnilateral: false
        )

        for language in allLanguages {
            let locale = language.locale
            XCTAssertEqual(
                WorkoutStrings.exerciseFeaturesLabel(for: allFeatures, locale: locale),
                featureKeys
                    .map { Localization.string($0, locale: locale) }
                    .joined(separator: ", ")
            )
            XCTAssertEqual(
                WorkoutStrings.exerciseFeaturesLabel(
                    for: makeExercise(name: "Bench Press"),
                    locale: locale
                ),
                Localization.string("exercise.no_secondary_muscles", locale: locale)
            )
            XCTAssertEqual(
                WorkoutStrings.profileHealthLabel(for: constrainedProfile, locale: locale),
                healthKeys
                    .map { Localization.string($0, locale: locale) }
                    .joined(separator: ", ")
            )
            XCTAssertEqual(
                WorkoutStrings.profileHealthLabel(for: emptyProfile, locale: locale),
                Localization.string("health.none", locale: locale)
            )
        }
    }

    func testPlanTitlesAndSpecializationNotesForAllLocales() {
        let dayTitles: [AppLanguage: String] = [
            .en: "Day 1: Full Body A",
            .ru: "День 1: Всё тело А",
            .es: "Día 1: Cuerpo completo A",
            .kk: "Күн 1: Бүкіл дене А",
            .uk: "День 1: Все тіло А",
            .pl: "Dzień 1: Całe ciało A",
        ]
        let emptyDayTitles: [AppLanguage: String] = [
            .en: "Day 1", .ru: "День 1", .es: "Día 1",
            .kk: "Күн 1", .uk: "День 1", .pl: "Dzień 1",
        ]
        let specializationNotes: [AppLanguage: String] = [
            .en: "Specialization: legs",
            .ru: "Специализация: ноги",
            .es: "Especialización: piernas",
            .kk: "Мамандандыру: аяқтар",
            .uk: "Спеціалізація: ноги",
            .pl: "Specjalizacja: nogi",
        ]

        for language in allLanguages {
            let locale = language.locale
            XCTAssertEqual(
                WorkoutStrings.planDayTitle(
                    dayIndex: 0,
                    canonicalName: "Full Body A",
                    locale: locale
                ),
                dayTitles[language]
            )
            XCTAssertEqual(
                WorkoutStrings.planDayTitle(
                    dayIndex: 0,
                    canonicalName: "",
                    locale: locale
                ),
                emptyDayTitles[language]
            )
            XCTAssertEqual(
                WorkoutStrings.specializationNote(for: .legs, locale: locale),
                specializationNotes[language]
            )
            XCTAssertEqual(
                WorkoutStrings.specializationNote(for: .none, locale: locale),
                ""
            )
        }
    }

    func testWorkoutErrorMessages() {
        XCTAssertEqual(
            WorkoutError.validation(code: "INVALID_NAME").message,
            WorkoutStrings.validationInvalidName
        )
        XCTAssertEqual(
            WorkoutError.validation(code: nil).message,
            WorkoutStrings.validationDefault
        )
        XCTAssertEqual(WorkoutError.database.message, WorkoutStrings.errorDatabase)
        XCTAssertEqual(WorkoutError.emptyPlan.message, WorkoutStrings.errorEmptyPlan)
        XCTAssertEqual(
            WorkoutError.unsupportedMeasurement.message,
            WorkoutStrings.errorUnsupportedMeasurement
        )
        let unsupported = NSError(
            domain: WorkoutBridgeErrorDomain,
            code: WPErrorCode.unsupportedMeasurement.rawValue
        )
        XCTAssertEqual(WorkoutError(error: unsupported), .unsupportedMeasurement)

        let missingProfile = NSError(
            domain: WorkoutBridgeErrorDomain,
            code: WPErrorCode.profileNotFound.rawValue
        )
        XCTAssertEqual(
            WorkoutError.message(for: missingProfile),
            WorkoutStrings.errorProfileNotFound
        )

        let invalidHeight = NSError(
            domain: WorkoutBridgeErrorDomain,
            code: WPErrorCode.validationFailed.rawValue,
            userInfo: [WPValidationErrorCodeKey: "HEIGHT_OUT_OF_RANGE"]
        )
        XCTAssertEqual(
            WorkoutError.message(for: invalidHeight),
            WorkoutStrings.validationHeightOutOfRange
        )

        let foreign = NSError(domain: "UnexpectedDomain", code: 1)
        XCTAssertEqual(WorkoutError.message(for: foreign), WorkoutStrings.errorUnknown)
    }

    @MainActor
    func testSavedPlanNotesRemainOpaqueAcrossLanguages() async throws {
        let savedRussianNote = "Специализация: ноги"
        let savedCustomNote = "Старая заметка"
        let plan = PlanInfo(
            id: 7,
            userId: 1,
            name: "План",
            goal: .strength,
            daysPerWeek: 4,
            isActive: true,
            notes: savedRussianNote,
            createdAt: Date(timeIntervalSince1970: 0),
            updatedAt: Date(timeIntervalSince1970: 0),
            days: [
                PlanDayInfo(
                    dayIndex: 0,
                    name: "Full Body A",
                    exercises: [
                        PlanExerciseInfo(
                            position: 0,
                            exerciseId: 3,
                            exerciseName: "Bench Press",
                            sets: 4,
                            reps: 6,
                            restSec: 120,
                            weightKg: 80,
                            notes: savedCustomNote
                        )
                    ]
                )
            ]
        )
        let client = MockWorkoutClient(plans: [plan])
        let viewModel = PlanDetailViewModel(planId: plan.id, client: client)
        await viewModel.load()
        let loaded = try XCTUnwrap(viewModel.plan)
        XCTAssertEqual(loaded.notes, savedRussianNote)
        XCTAssertEqual(loaded.days.first?.exercises.first?.notes, savedCustomNote)
        XCTAssertNotEqual(
            loaded.notes,
            WorkoutStrings.specializationNote(for: .legs, locale: Locale(identifier: "en"))
        )
    }

    // MARK: - Fixtures

    private func makeProfile(
        healthConstraints: HealthConstraint,
        avoidAxialLoading: Bool,
        avoidSpinalFlexion: Bool,
        avoidOverheadMotion: Bool,
        avoidDeepKneeFlexion: Bool,
        preferUnilateral: Bool
    ) -> UserProfile {
        let now = Date(timeIntervalSince1970: 0)
        return UserProfile(
            id: 1,
            name: "Тест",
            ageYears: 30,
            gender: .male,
            heightCm: 175,
            weightKg: 75,
            bodyFatPct: -1,
            trainingAgeMonths: 0,
            level: .novice,
            goal: .hypertrophy,
            frequency: .days3,
            availableEquipment: .all,
            healthConstraints: healthConstraints,
            avoidAxialLoading: avoidAxialLoading,
            avoidSpinalFlexion: avoidSpinalFlexion,
            avoidOverheadMotion: avoidOverheadMotion,
            avoidDeepKneeFlexion: avoidDeepKneeFlexion,
            preferUnilateral: preferUnilateral,
            maxSessionMinutes: nil,
            customNotes: "",
            bmi: 24.49,
            bmrKcal: 1700,
            tdeeKcal: 2300,
            ffmi: 0,
            targetCalories: 2600,
            createdAt: now,
            updatedAt: now
        )
    }

    private func makeExercise(
        name: String,
        isPowerliftingLift: Bool = false,
        hasAxialLoading: Bool = false,
        hasSpinalFlexion: Bool = false,
        hasOverheadMotion: Bool = false,
        hasDeepKneeFlexion: Bool = false,
        isUnilateral: Bool = false
    ) -> Exercise {
        Exercise(
            id: 1,
            name: name,
            exerciseDescription: "",
            primaryMuscle: .chestUpper,
            secondaryMuscles: [],
            structure: .compound,
            kind: .resistance,
            measurement: .reps,
            purposeType: .main,
            movementPattern: .pushHorizontal,
            requiredEquipment: .barbell,
            optionalEquipment: [],
            difficulty: 3,
            met: 5.0,
            estimatedSetDurationSec: 60,
            instructions: "",
            videoUrl: "",
            isPowerliftingLift: isPowerliftingLift,
            hasAxialLoading: hasAxialLoading,
            hasSpinalFlexion: hasSpinalFlexion,
            hasOverheadMotion: hasOverheadMotion,
            hasDeepKneeFlexion: hasDeepKneeFlexion,
            isUnilateral: isUnilateral,
            regressionId: nil,
            progressionId: nil,
            selectionPriority: 100
        )
    }
}
