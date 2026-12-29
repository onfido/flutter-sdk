//
//  StartBridge.swift
//  onfido_sdk
//
//  Created by Pedro Henrique on 18/07/2022.
//

import Foundation
import Onfido

/// Dart language passes a dictionary to the Start Bridge class as a parameter,
/// The start bridge checks the values of the dictionary and then maps it to Swift APIs
struct StartBridge: BaseBridge {

    let name: String = "start"
    let assetProvider: FlutterPluginRegistrar
    
    func invoke(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
        do {
            guard let args = call.arguments as? NSDictionary else {
                throw NSError(domain: "Invalid arguments for start method", code: 500)
            }

            let onfidoBuilder = try OnfidoConfig.builder(with: args, assetProvider: assetProvider)
            let onfidoFlow = OnfidoFlow(withConfiguration: try onfidoBuilder.build())

            onfidoFlow.with(responseHandler: {
                switch $0 {
                case .success(let data):
                    let serialized = data.map { $0.serialize() }
                    result(serialized)

                case .error(let error):
                    let errorDetails = StartBridge.extractDetails(from: error)
                    result(FlutterError(code: "error", message: error.localizedDescription, details: errorDetails))

                case .cancel:
                    result(FlutterError(code: "exit", message: "User canceled the flow", details: nil))

                @unknown default:
                    result(FlutterError())
                }
            })
            
            guard let viewController = getPresentingViewController() else {
                result(FlutterError(code: "configuration", message: "There is no viewController to present Onfido flow", details: nil))
                return
            }

            try onfidoFlow.run(from: viewController, presentationStyle: .fullScreen)
        } catch {
            result(FlutterError(code: "configuration", message: error.localizedDescription, details: "\(error)"))
        }
    }
}
