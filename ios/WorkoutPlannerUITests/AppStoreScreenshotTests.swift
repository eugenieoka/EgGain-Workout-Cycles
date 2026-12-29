import XCTest

final class AppStoreScreenshotTests: XCTestCase {
    private struct LocaleConfig {
        let lang: String
        let aboutLabel: String
        let generateLabel: String
        let generatedLabel: String
        let exerciseName: String
        let planNameField: String
        let savePlanButton: String
        let planSavedAlert: String
        let planName: String
    }

    private let en = LocaleConfig(
        lang: "en",
        aboutLabel: "About",
        generateLabel: "Generate plan",
        generatedLabel: "Generated plan",
        exerciseName: "Barbell Back Squat",
        planNameField: "Plan name",
        savePlanButton: "Save plan",
        planSavedAlert: "Plan saved",
        planName: "Weekly Strength Plan"
    )

    private let ru = LocaleConfig(
        lang: "ru",
        aboutLabel: "О приложении",
        generateLabel: "Сгенерировать план",
        generatedLabel: "Сгенерированный план",
        exerciseName: "Приседания со штангой",
        planNameField: "Название плана",
        savePlanButton: "Сохранить план",
        planSavedAlert: "План сохранён",
        planName: "Силовой план на неделю"
    )

    @MainActor
    func testCaptureAppStoreScreenshots() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        XCTAssertTrue(app.tabBars.buttons.element(boundBy: 0).waitForExistence(timeout: 15))

        createDemoProfile(in: app)
        createDemoPlan(in: app, config: en)

        selectTab(0, in: app)
        waitForStaticText("Alex", in: app)
        capture("en-01-profiles")

        app.staticTexts["Alex"].firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Alex"].waitForExistence(timeout: 5))
        capture("en-02-profile")
        goBack(in: app)

        captureCatalogScreens(in: app, config: en)
        captureGeneratorScreen(in: app, config: en, saveNewPlan: false)
        capturePlanDetail(in: app, config: en)
        captureAboutScreen(in: app, config: en)
        assertLanguage(app, expectedTitle: "Profiles")

        app.terminate()

        let appRu = XCUIApplication()
        appRu.launchArguments = ["-AppleLanguages", "(ru)", "-AppleLocale", "ru_RU"]
        appRu.launch()
        XCTAssertTrue(appRu.tabBars.buttons.element(boundBy: 0).waitForExistence(timeout: 15))
        waitForStaticText("Alex", in: appRu)
        XCTAssertTrue(appRu.navigationBars["Профили"].waitForExistence(timeout: 5))
        capture("ru-01-profiles")

        appRu.staticTexts["Alex"].firstMatch.tap()
        XCTAssertTrue(appRu.navigationBars["Alex"].waitForExistence(timeout: 5))
        capture("ru-02-profile")
        goBack(in: appRu)

        captureCatalogScreens(in: appRu, config: ru)
        captureGeneratorScreen(in: appRu, config: ru, saveNewPlan: true)
        capturePlanDetail(in: appRu, config: ru)
        captureAboutScreen(in: appRu, config: ru)
        assertLanguage(appRu, expectedTitle: "Профили")
    }

    // MARK: - Seeding

    private func createDemoProfile(in app: XCUIApplication) {
        let createButton = app.buttons["Create profile"].firstMatch
        XCTAssertTrue(createButton.waitForExistence(timeout: 10))
        createButton.tap()

        let nameField = app.textFields["Name"].firstMatch
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText("Alex")
        dismissKeyboard(in: app)

        let saveButton = app.navigationBars.buttons["Save"].firstMatch
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        saveButton.tap()
        waitForStaticText("Alex", in: app)
    }

    private func createDemoPlan(in app: XCUIApplication, config: LocaleConfig) {
        selectTab(2, in: app)
        let generateButton = app.buttons[config.generateLabel].firstMatch
        XCTAssertTrue(generateButton.waitForExistence(timeout: 10))
        generateButton.tap()

        let generatedHeader = app.staticTexts[config.generatedLabel].firstMatch
        XCTAssertTrue(generatedHeader.waitForExistence(timeout: 15))

        savePlan(in: app, config: config)
    }

    private func savePlan(in app: XCUIApplication, config: LocaleConfig) {
        let planNameField = app.textFields[config.planNameField].firstMatch
        scrollTo(planNameField, in: app)
        planNameField.tap()
        planNameField.typeText(config.planName)
        dismissKeyboard(in: app)

        let savePlanButton = app.buttons[config.savePlanButton].firstMatch
        scrollTo(savePlanButton, in: app)
        savePlanButton.tap()

        let alert = app.alerts[config.planSavedAlert].firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout: 10))
        alert.buttons["OK"].firstMatch.tap()
        dismissKeyboardTips(in: app)
    }

    // MARK: - Screens

    private func captureCatalogScreens(in app: XCUIApplication, config: LocaleConfig) {
        selectTab(1, in: app)
        let searchField = app.searchFields.firstMatch
        XCTAssertTrue(searchField.waitForExistence(timeout: 10))
        XCTAssertTrue(app.cells.firstMatch.waitForExistence(timeout: 10))
        capture("\(config.lang)-03-catalog")

        searchField.tap()
        searchField.typeText(config.exerciseName)
        dismissKeyboard(in: app)
        let exerciseCell = app.staticTexts[config.exerciseName].firstMatch
        XCTAssertTrue(exerciseCell.waitForExistence(timeout: 10))
        exerciseCell.tap()
        XCTAssertTrue(app.staticTexts[config.exerciseName].firstMatch.waitForExistence(timeout: 10))
        capture("\(config.lang)-04-exercise")
        goBack(in: app)
    }

    private func captureGeneratorScreen(
        in app: XCUIApplication,
        config: LocaleConfig,
        saveNewPlan: Bool
    ) {
        selectTab(2, in: app)
        scrollToTop(in: app)
        let generateButton = app.buttons[config.generateLabel].firstMatch
        XCTAssertTrue(generateButton.waitForExistence(timeout: 10))
        if !app.staticTexts[config.generatedLabel].firstMatch.waitForExistence(timeout: 2) {
            generateButton.tap()
            XCTAssertTrue(app.staticTexts[config.generatedLabel].firstMatch.waitForExistence(timeout: 15))
        }
        scrollToTop(in: app)
        capture("\(config.lang)-05-generator")
        if saveNewPlan {
            savePlan(in: app, config: config)
        }
    }

    private func capturePlanDetail(in app: XCUIApplication, config: LocaleConfig) {
        selectTab(3, in: app)
        let planRow = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH %@", config.planName)
        ).firstMatch
        XCTAssertTrue(planRow.waitForExistence(timeout: 10))
        planRow.tap()
        XCTAssertTrue(app.navigationBars[config.planName].waitForExistence(timeout: 10))
        capture("\(config.lang)-06-plan-detail")
        goBack(in: app)
    }

    private func captureAboutScreen(in app: XCUIApplication, config: LocaleConfig) {
        selectTab(0, in: app)
        let aboutButton = app.navigationBars.buttons[config.aboutLabel].firstMatch
        XCTAssertTrue(aboutButton.waitForExistence(timeout: 10))
        aboutButton.tap()
        XCTAssertTrue(app.navigationBars[config.aboutLabel].waitForExistence(timeout: 5))
        capture("\(config.lang)-07-about")
        goBack(in: app)
    }

    // MARK: - Helpers

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func selectTab(_ index: Int, in app: XCUIApplication) {
        dismissKeyboardTips(in: app)
        let tab = app.tabBars.buttons.element(boundBy: index)
        XCTAssertTrue(tab.waitForExistence(timeout: 10))
        tab.tap()
    }

    private func dismissKeyboardTips(in app: XCUIApplication) {
        let continueButton = app.buttons["Continue"].firstMatch
        if continueButton.waitForExistence(timeout: 1) {
            continueButton.tap()
        }
    }

    private func dismissKeyboard(in app: XCUIApplication) {
        dismissKeyboardTips(in: app)
        let returnKey = app.keyboards.buttons["Return"].firstMatch
        if returnKey.waitForExistence(timeout: 1) {
            returnKey.tap()
        }
        dismissKeyboardTips(in: app)
    }

    private func goBack(in app: XCUIApplication) {
        let backButton = app.navigationBars.buttons.element(boundBy: 0)
        XCTAssertTrue(backButton.waitForExistence(timeout: 5))
        backButton.tap()
    }

    private func waitForStaticText(_ text: String, in app: XCUIApplication) {
        XCTAssertTrue(app.staticTexts[text].firstMatch.waitForExistence(timeout: 10))
    }

    private func scrollTo(_ element: XCUIElement, in app: XCUIApplication) {
        var attempts = 0
        while !element.isHittable && attempts < 8 {
            app.swipeUp()
            attempts += 1
        }
        XCTAssertTrue(element.isHittable)
    }

    private func scrollToTop(in app: XCUIApplication) {
        for _ in 0..<3 {
            app.swipeDown()
        }
    }

    private func assertLanguage(_ app: XCUIApplication, expectedTitle: String) {
        XCTAssertTrue(app.navigationBars[expectedTitle].waitForExistence(timeout: 5))
    }
}
