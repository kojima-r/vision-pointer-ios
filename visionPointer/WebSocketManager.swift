//
//  WebSocketManager.swift
//  visionPointer
//
//  Created by Noah Miyabayashi on 2024/08/28.
//

import Foundation

protocol WebSocketManagerDelegate: AnyObject {
    func didConnect()
    func didDisconnect(with error: Error?)
    func didReceiveError(_ error: Error)
}

class WebSocketManager {
    static let shared = WebSocketManager()
        private var webSocketTask: URLSessionWebSocketTask?
        private let urlSession: URLSession
        var delegate: WebSocketManagerDelegate?
    
    private init() {
        urlSession = URLSession(configuration: .default)
    }

    func connect(address: String, port: String) {
        let url = URL(string: "ws://\(address):\(port)/")!
        webSocketTask = urlSession.webSocketTask(with: url)
        webSocketTask?.resume()
        
        // 接続が確立されたときの処理
        delegate?.didConnect()
        
        // メッセージ受信関数、現在は必要なし
        //receiveMessage()
    }

    func disconnect() {
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        delegate?.didDisconnect(with: nil)
    }

    private func receiveMessage() {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .failure(let error):
                self?.delegate?.didReceiveError(error)
            case .success(let message):
                self?.processMessage(message)
                self?.receiveMessage()
            }
        }
    }
    
    private func processMessage(_ message: URLSessionWebSocketTask.Message) {
        // メッセージ処理
    }
}
