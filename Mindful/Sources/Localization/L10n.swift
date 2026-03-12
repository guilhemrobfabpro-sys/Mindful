import Foundation

// MARK: - Localization Helper

enum L10n {
    enum Splash {
        static let tagline = NSLocalizedString("splash.tagline", comment: "")
    }

    enum Onboarding {
        static let getStarted = NSLocalizedString("onboarding.getStarted", comment: "")
        static let setupFamily = NSLocalizedString("onboarding.setupFamily", comment: "")
        static let joinFamily = NSLocalizedString("onboarding.joinFamily", comment: "")
        static let ageConfirmation = NSLocalizedString("onboarding.ageConfirmation", comment: "")
        static let next = NSLocalizedString("onboarding.next", comment: "")
        static let skip = NSLocalizedString("onboarding.skip", comment: "")
        static let done = NSLocalizedString("onboarding.done", comment: "")

        enum Welcome {
            static let title = NSLocalizedString("onboarding.welcome.title", comment: "")
            static let subtitle = NSLocalizedString("onboarding.welcome.subtitle", comment: "")
        }

        enum Account {
            static let title = NSLocalizedString("onboarding.account.title", comment: "")
            static let continueApple = NSLocalizedString("onboarding.account.continueApple", comment: "")
            static let continueGoogle = NSLocalizedString("onboarding.account.continueGoogle", comment: "")
            static let continueEmail = NSLocalizedString("onboarding.account.continueEmail", comment: "")
            static let email = NSLocalizedString("onboarding.account.email", comment: "")
            static let password = NSLocalizedString("onboarding.account.password", comment: "")
            static let termsAgree = NSLocalizedString("onboarding.account.termsAgree", comment: "")
            static let disclaimer = NSLocalizedString("onboarding.account.disclaimer", comment: "")
        }

        enum Profile {
            static let title = NSLocalizedString("onboarding.profile.title", comment: "")
            static let subtitle = NSLocalizedString("onboarding.profile.subtitle", comment: "")
            static let situation = NSLocalizedString("onboarding.profile.situation", comment: "")
            static let motivation = NSLocalizedString("onboarding.profile.motivation", comment: "")
            static let apps = NSLocalizedString("onboarding.profile.apps", comment: "")
        }

        enum Assessment {
            static let title = NSLocalizedString("onboarding.assessment.title", comment: "")
            static let subtitle = NSLocalizedString("onboarding.assessment.subtitle", comment: "")
        }

        enum Goals {
            static let title = NSLocalizedString("onboarding.goals.title", comment: "")
            static let successQuestion = NSLocalizedString("onboarding.goals.successQuestion", comment: "")
            static let motivationQuestion = NSLocalizedString("onboarding.goals.motivationQuestion", comment: "")
            static let barrierQuestion = NSLocalizedString("onboarding.goals.barrierQuestion", comment: "")
        }

        enum Permissions {
            static let title = NSLocalizedString("onboarding.permissions.title", comment: "")
            static let notificationsTitle = NSLocalizedString("onboarding.permissions.notificationsTitle", comment: "")
            static let notificationsDesc = NSLocalizedString("onboarding.permissions.notificationsDesc", comment: "")
            static let screenTimeTitle = NSLocalizedString("onboarding.permissions.screenTimeTitle", comment: "")
            static let screenTimeDesc = NSLocalizedString("onboarding.permissions.screenTimeDesc", comment: "")
            static let enable = NSLocalizedString("onboarding.permissions.enable", comment: "")
            static let later = NSLocalizedString("onboarding.permissions.later", comment: "")
        }

        enum FirstSession {
            static let title = NSLocalizedString("onboarding.firstSession.title", comment: "")
            static let subtitle = NSLocalizedString("onboarding.firstSession.subtitle", comment: "")
            static let startMeditation = NSLocalizedString("onboarding.firstSession.startMeditation", comment: "")
        }
    }

    enum Tab {
        static let today = NSLocalizedString("tab.today", comment: "")
        static let breathe = NSLocalizedString("tab.breathe", comment: "")
        static let progress = NSLocalizedString("tab.progress", comment: "")
        static let family = NSLocalizedString("tab.family", comment: "")
        static let settings = NSLocalizedString("tab.settings", comment: "")
    }

    enum Today {
        static let greeting = NSLocalizedString("today.greeting", comment: "")
        static let dailyChallenge = NSLocalizedString("today.dailyChallenge", comment: "")
        static let timeReclaimed = NSLocalizedString("today.timeReclaimed", comment: "")
        static let frictionMoments = NSLocalizedString("today.frictionMoments", comment: "")
        static let streak = NSLocalizedString("today.streak", comment: "")
        static let quickMeditation = NSLocalizedString("today.quickMeditation", comment: "")
        static let completed = NSLocalizedString("today.completed", comment: "")
        static let bypassed = NSLocalizedString("today.bypassed", comment: "")
    }

    enum Meditation {
        static let title = NSLocalizedString("meditation.title", comment: "")
        static let minutes = NSLocalizedString("meditation.minutes", comment: "")
        static let anchorBreathing = NSLocalizedString("meditation.anchorBreathing", comment: "")
        static let grounding = NSLocalizedString("meditation.grounding", comment: "")
        static let bodyScan = NSLocalizedString("meditation.bodyScan", comment: "")
        static let urgeSurfing = NSLocalizedString("meditation.urgeSurfing", comment: "")
        static let morningIntention = NSLocalizedString("meditation.morningIntention", comment: "")
        static let studyReset = NSLocalizedString("meditation.studyReset", comment: "")
        static let sleepWindDown = NSLocalizedString("meditation.sleepWindDown", comment: "")
    }

    enum Progress {
        static let title = NSLocalizedString("progress.title", comment: "")
        static let currentStreak = NSLocalizedString("progress.currentStreak", comment: "")
        static let longestStreak = NSLocalizedString("progress.longestStreak", comment: "")
        static let totalReclaimed = NSLocalizedString("progress.totalReclaimed", comment: "")
        static let thisWeek = NSLocalizedString("progress.thisWeek", comment: "")
        static let cbtCompleted = NSLocalizedString("progress.cbtCompleted", comment: "")
        static let days = NSLocalizedString("progress.days", comment: "")
    }

    enum Friction {
        static let nudgeTitle = NSLocalizedString("friction.nudge.title", comment: "")
        static let nudgeMessage = NSLocalizedString("friction.nudge.message", comment: "")
        static let continueAnyway = NSLocalizedString("friction.continueAnyway", comment: "")
        static let doSomethingElse = NSLocalizedString("friction.doSomethingElse", comment: "")
        static let breathingTitle = NSLocalizedString("friction.breathing.title", comment: "")
        static let breathingInhale = NSLocalizedString("friction.breathing.inhale", comment: "")
        static let breathingHold = NSLocalizedString("friction.breathing.hold", comment: "")
        static let breathingExhale = NSLocalizedString("friction.breathing.exhale", comment: "")
        static let cbtTitle = NSLocalizedString("friction.cbt.title", comment: "")
        static let timedPauseTitle = NSLocalizedString("friction.timedPause.title", comment: "")
    }

    enum CBT {
        static let identify = NSLocalizedString("cbt.identify", comment: "")
        static let notice = NSLocalizedString("cbt.notice", comment: "")
        static let reframe = NSLocalizedString("cbt.reframe", comment: "")
        static let choose = NSLocalizedString("cbt.choose", comment: "")
    }

    enum Emergency {
        static let title = NSLocalizedString("emergency.title", comment: "")
        static let breathing = NSLocalizedString("emergency.breathing", comment: "")
        static let grounding = NSLocalizedString("emergency.grounding", comment: "")
        static let contacts = NSLocalizedString("emergency.contacts", comment: "")
        static let resources = NSLocalizedString("emergency.resources", comment: "")
    }

    enum Settings {
        static let title = NSLocalizedString("settings.title", comment: "")
        static let account = NSLocalizedString("settings.account", comment: "")
        static let subscription = NSLocalizedString("settings.subscription", comment: "")
        static let notifications = NSLocalizedString("settings.notifications", comment: "")
        static let appSelection = NSLocalizedString("settings.appSelection", comment: "")
        static let privacy = NSLocalizedString("settings.privacy", comment: "")
        static let about = NSLocalizedString("settings.about", comment: "")
        static let signOut = NSLocalizedString("settings.signOut", comment: "")
        static let deleteAccount = NSLocalizedString("settings.deleteAccount", comment: "")
    }

    enum Recap {
        static let title = NSLocalizedString("recap.title", comment: "")
        static let minutesReclaimed = NSLocalizedString("recap.minutesReclaimed", comment: "")
        static let topMoment = NSLocalizedString("recap.topMoment", comment: "")
        static let insight = NSLocalizedString("recap.insight", comment: "")
        static let tomorrowChallenge = NSLocalizedString("recap.tomorrowChallenge", comment: "")
    }

    enum Family {
        static let parentDashboard = NSLocalizedString("family.parentDashboard", comment: "")
        static let inviteCode = NSLocalizedString("family.inviteCode", comment: "")
        static let enterCode = NSLocalizedString("family.enterCode", comment: "")
        static let childSummary = NSLocalizedString("family.childSummary", comment: "")
    }

    enum Premium {
        static let title = NSLocalizedString("premium.title", comment: "")
        static let monthlyPrice = NSLocalizedString("premium.monthlyPrice", comment: "")
        static let annualPrice = NSLocalizedString("premium.annualPrice", comment: "")
        static let startTrial = NSLocalizedString("premium.startTrial", comment: "")
        static let restorePurchases = NSLocalizedString("premium.restorePurchases", comment: "")
    }
}
