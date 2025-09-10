//
//  AppDelegate.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 07/08/25.
//

import Foundation
import SwiftUI
import BackgroundTasks

class AppDelegate: NSObject, UIApplicationDelegate {
    
    internal func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        
        registerBackgroundTasks()
        scheduleSixHourSync()
            
        print("Background tasks registradas e agendadas")
        
        return true
    }
    
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
          let sceneConfig: UISceneConfiguration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
          sceneConfig.delegateClass = SceneDelegate.self
          return sceneConfig
      }
    
    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data) }
        let token = tokenParts.joined()
        print("Device Token: \(token)")
    }

    func application(_ application: UIApplication,
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Erro ao registrar push: \(error)")
    }
    

    func registerBackgroundTasks() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: "jessicasouza.ribbonss", using: nil) { task in
            self.handleSyncTask(task: task as! BGAppRefreshTask)
        }
        print("Task registrada com BGTaskScheduler")
    }
    

    func scheduleSixHourSync() {
        let request = BGAppRefreshTaskRequest(identifier: "jessicasouza.ribbonss")
        request.earliestBeginDate = Date(timeIntervalSinceNow: 60)
        
        do {
            try BGTaskScheduler.shared.submit(request)
            print("Sync agendado para daqui a 6 horas")
        } catch {
            print("Erro ao agendar task: \(error.localizedDescription)")
        }
    }
    

    func handleSyncTask(task: BGAppRefreshTask) {
        print("Background task iniciada")
        
        scheduleSixHourSync()
        
        task.expirationHandler = {
            print("Task expirada")
        }
        
        Task {
            await BackgroundSyncService.shared.syncWithAPIS()
            task.setTaskCompleted(success: true)
            print("Background task concluída")
        }
    }




    
}
