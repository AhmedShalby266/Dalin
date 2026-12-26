import Flutter
import HealthKit
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let healthChannelName = "com.dalin.nutrition/health_connect"
  private lazy var healthStore = HKHealthStore()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    }

    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: healthChannelName,
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        self?.handleHealthCall(call: call, result: result)
      }

      let utilsChannel = FlutterMethodChannel(
        name: "com.dalin.nutrition/app_utils",
        binaryMessenger: controller.binaryMessenger
      )
      utilsChannel.setMethodCallHandler { call, result in
        switch call.method {
        case "openUrl":
          if let args = call.arguments as? [String: Any],
             let raw = args["url"] as? String,
             (raw.hasPrefix("https://") || raw.hasPrefix("http://")),
             let url = URL(string: raw) {
            DispatchQueue.main.async {
              UIApplication.shared.open(url, options: [:]) { ok in
                result(ok)
              }
            }
          } else {
            result(false)
          }
        case "getAppVersion":
          let info = Bundle.main.infoDictionary
          let versionName = (info?["CFBundleShortVersionString"] as? String) ?? "1.0.0"
          let buildStr = (info?["CFBundleVersion"] as? String) ?? "1"
          let buildNum = Int(buildStr) ?? 1
          result([
            "versionName": versionName,
            "buildNumber": buildNum,
          ])
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Checks whether this signed binary actually includes the HealthKit entitlement.
  /// Prevents an uncatchable ObjC NSInvalidArgumentException when sideloaded with a
  /// free Apple ID (AltStore/Sideloadly) where HealthKit capability is not provisioned.
  private func hasHealthKitEntitlement() -> Bool {
    guard HKHealthStore.isHealthDataAvailable() else { return false }
    if let profilePath = Bundle.main.path(forResource: "embedded", ofType: "mobileprovision"),
       let data = try? Data(contentsOf: URL(fileURLWithPath: profilePath)),
       let content = String(data: data, encoding: .isoLatin1) {
      return content.contains("com.apple.developer.healthkit")
    }
    #if targetEnvironment(simulator)
    return true
    #else
    if let receiptPath = Bundle.main.appStoreReceiptURL?.path {
      return FileManager.default.fileExists(atPath: receiptPath)
    }
    return false
    #endif
  }

  private func readTypes() -> Set<HKObjectType> {
    var types = Set<HKObjectType>()
    if let steps = HKObjectType.quantityType(forIdentifier: .stepCount) {
      types.insert(steps)
    }
    if let dist = HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning) {
      types.insert(dist)
    }
    if let energy = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) {
      types.insert(energy)
    }
    if let weight = HKObjectType.quantityType(forIdentifier: .bodyMass) {
      types.insert(weight)
    }
    if let sleep = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) {
      types.insert(sleep)
    }
    return types
  }

  private func handleHealthCall(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getStatus":
      guard hasHealthKitEntitlement() else {
        result([
          "status": "unavailable",
          "hasPermissions": false,
          "allGranted": false,
          "installedApps": ["apple_health"],
        ])
        return
      }
      let authorized = UserDefaults.standard.bool(forKey: "dalin_ios_healthkit_authorized")
      result([
        "status": "available",
        "hasPermissions": authorized,
        "allGranted": authorized,
        "hasDistance": authorized,
        "hasCalories": authorized,
        "hasSleep": authorized,
        "hasWeight": authorized,
        "installedApps": ["apple_health"],
      ])

    case "requestPermissions":
      guard hasHealthKitEntitlement() else {
        result(["granted": false])
        return
      }
      healthStore.requestAuthorization(toShare: nil, read: readTypes()) { success, _ in
        if success {
          UserDefaults.standard.set(true, forKey: "dalin_ios_healthkit_authorized")
        }
        DispatchQueue.main.async {
          result(["granted": success])
        }
      }

    case "readDailySummary":
      guard hasHealthKitEntitlement() else {
        result(["synced": false, "reason": "unavailable"])
        return
      }
      guard let args = call.arguments as? [String: Any],
            let startMs = args["startEpochMillis"] as? NSNumber,
            let endMs = args["endEpochMillis"] as? NSNumber else {
        result(["synced": false, "reason": "error"])
        return
      }
      let start = Date(timeIntervalSince1970: startMs.doubleValue / 1000.0)
      let end = Date(timeIntervalSince1970: endMs.doubleValue / 1000.0)
      readDailySummary(start: start, end: end, result: result)

    case "readSleepAndWeight":
      guard hasHealthKitEntitlement() else {
        result(["synced": false, "reason": "unavailable"])
        return
      }
      guard let args = call.arguments as? [String: Any],
            let sleepStartMs = args["sleepStartMillis"] as? NSNumber,
            let sleepEndMs = args["sleepEndMillis"] as? NSNumber,
            let weightStartMs = args["weightStartMillis"] as? NSNumber,
            let weightEndMs = args["weightEndMillis"] as? NSNumber else {
        result(["synced": false, "reason": "error"])
        return
      }
      readSleepAndWeight(
        sleepStart: Date(timeIntervalSince1970: sleepStartMs.doubleValue / 1000.0),
        sleepEnd: Date(timeIntervalSince1970: sleepEndMs.doubleValue / 1000.0),
        weightStart: Date(timeIntervalSince1970: weightStartMs.doubleValue / 1000.0),
        weightEnd: Date(timeIntervalSince1970: weightEndMs.doubleValue / 1000.0),
        result: result
      )

    case "openSettings":
      DispatchQueue.main.async {
        if let healthUrl = URL(string: "x-apple-health://"),
           UIApplication.shared.canOpenURL(healthUrl) {
          UIApplication.shared.open(healthUrl, options: [:]) { ok in
            result(ok)
          }
        } else if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
          UIApplication.shared.open(settingsUrl, options: [:]) { ok in
            result(ok)
          }
        } else {
          result(false)
        }
      }

    case "installHealthConnect":
      result(false)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func readDailySummary(start: Date, end: Date, result: @escaping FlutterResult) {
    let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
    let group = DispatchGroup()
    var stepsValue = 0
    var distanceKmValue: Double?
    var activeKcalValue: Int?

    if let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) {
      group.enter()
      let q = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
        if let sum = stats?.sumQuantity() {
          stepsValue = Int(sum.doubleValue(for: HKUnit.count()).rounded())
        }
        group.leave()
      }
      healthStore.execute(q)
    }

    if let distType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning) {
      group.enter()
      let q = HKStatisticsQuery(quantityType: distType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
        if let sum = stats?.sumQuantity() {
          let meters = sum.doubleValue(for: HKUnit.meter())
          if meters > 0 {
            distanceKmValue = (meters / 1000.0)
          }
        }
        group.leave()
      }
      healthStore.execute(q)
    }

    if let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) {
      group.enter()
      let q = HKStatisticsQuery(quantityType: energyType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
        if let sum = stats?.sumQuantity() {
          let kcal = Int(sum.doubleValue(for: HKUnit.kilocalorie()).rounded())
          if kcal > 0 {
            activeKcalValue = kcal
          }
        }
        group.leave()
      }
      healthStore.execute(q)
    }

    group.notify(queue: .main) {
      var payload: [String: Any] = [
        "synced": true,
        "steps": stepsValue,
        "source": "apple_health",
      ]
      if let d = distanceKmValue {
        payload["distanceKm"] = d
      }
      if let kcal = activeKcalValue {
        payload["activeCalories"] = kcal
      }
      result(payload)
    }
  }

  private func readSleepAndWeight(
    sleepStart: Date,
    sleepEnd: Date,
    weightStart: Date,
    weightEnd: Date,
    result: @escaping FlutterResult
  ) {
    let group = DispatchGroup()
    var sleepMinutesValue: Int?
    var weightKgValue: Double?
    var weightEpochMs: Int64?

    if let sleepType = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis) {
      group.enter()
      let pred = HKQuery.predicateForSamples(withStart: sleepStart, end: sleepEnd, options: [])
      let q = HKSampleQuery(sampleType: sleepType, predicate: pred, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, _ in
        if let categorySamples = samples as? [HKCategorySample] {
          var totalSeconds: TimeInterval = 0
          for sample in categorySamples {
            let isAsleep: Bool
            if #available(iOS 16.0, *) {
              isAsleep = sample.value == HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue
                || sample.value == HKCategoryValueSleepAnalysis.asleepCore.rawValue
                || sample.value == HKCategoryValueSleepAnalysis.asleepDeep.rawValue
                || sample.value == HKCategoryValueSleepAnalysis.asleepREM.rawValue
            } else {
              isAsleep = sample.value == HKCategoryValueSleepAnalysis.asleep.rawValue
            }
            if isAsleep {
              totalSeconds += sample.endDate.timeIntervalSince(sample.startDate)
            }
          }
          let mins = Int((totalSeconds / 60.0).rounded())
          if mins > 0 {
            sleepMinutesValue = mins
          }
        }
        group.leave()
      }
      healthStore.execute(q)
    }

    if let weightType = HKQuantityType.quantityType(forIdentifier: .bodyMass) {
      group.enter()
      let pred = HKQuery.predicateForSamples(withStart: weightStart, end: weightEnd, options: .strictStartDate)
      let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
      let q = HKSampleQuery(sampleType: weightType, predicate: pred, limit: 1, sortDescriptors: [sort]) { _, samples, _ in
        if let sample = samples?.first as? HKQuantitySample {
          let kg = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .kilo))
          if kg > 0 {
            weightKgValue = kg
            weightEpochMs = Int64(sample.endDate.timeIntervalSince1970 * 1000.0)
          }
        }
        group.leave()
      }
      healthStore.execute(q)
    }

    group.notify(queue: .main) {
      var payload: [String: Any] = [
        "synced": true,
        "source": "apple_health",
      ]
      if let mins = sleepMinutesValue {
        payload["sleepMinutes"] = mins
      }
      if let kg = weightKgValue {
        payload["weightKg"] = kg
      }
      if let ms = weightEpochMs {
        payload["weightEpochMillis"] = ms
      }
      result(payload)
    }
  }
}
