//
//  VisionPointerApp.swift
//  visionPointer
//
//  Created by Noah Miyabayashi on 2024/08/28.
//

import SwiftUI

class WebSocketViewModel: ObservableObject {
    @Published var isConnected = false
    @Published var connectionError: String?
    @Published var errorLog: String = ""

    private var webSocketTask: URLSessionWebSocketTask?
    private let urlSession: URLSession

    init() {
        urlSession = URLSession(configuration: .default)
        print("WebSocketViewModel: Initialized")
    }

    func connect(address: String, port: String) {
        print("WebSocketViewModel: Attempting to connect to ws://\(address):\(port)/")
        
        guard let url = URL(string: "ws://\(address):\(port)/") else {
            addErrorLog("URLが無効です")
            print("WebSocketViewModel: Invalid URL")
            return
        }

        self.isConnected = true
        
        webSocketTask = urlSession.webSocketTask(with: url)
        webSocketTask?.resume()
        print("WebSocketViewModel: WebSocket connection started")
        receiveMessage()
    }
    
    private func receiveMessage() {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .failure(let error):
                DispatchQueue.main.async {
                    print("WebSocketViewModel: Failed to receive message - \(error.localizedDescription)")
                    self?.isConnected = false
                    self?.connectionError = "Connection failed: \(error.localizedDescription)"
                    self?.addErrorLog("WebSocketエラー: \(error.localizedDescription)")
                }
            case .success(let message):
                DispatchQueue.main.async {
                    print("WebSocketViewModel: Message received successfully: \(message)")
                    self?.isConnected = true
                }
                self?.receiveMessage() // Waiting for the next message
            }
        }
    }
    
    func sendMessage(_ message: String) {
        guard let webSocketTask = webSocketTask else {
            print("WebSocketViewModel: WebSocket task is nil, message not sent")
            return
        }
        
        print("WebSocketViewModel: Sending message: \(message)")
        let messageToSend = URLSessionWebSocketTask.Message.string(message)
        
        webSocketTask.send(messageToSend) { error in
            if let error = error {
                DispatchQueue.main.async {
                    print("WebSocketViewModel: Failed to send message - \(error.localizedDescription)")
                    self.connectionError = error.localizedDescription
                    self.addErrorLog("メッセージの送信に失敗: \(error.localizedDescription)")
                }
            } else {
                print("WebSocketViewModel: Message sent successfully")
            }
        }
    }

    // addErrorLog関数の実装
    private func addErrorLog(_ error: String) {
        DispatchQueue.main.async {
            self.errorLog += "\(error)\n" // エラーメッセージをログに追加
        }
    }
    
    func disconnect() {
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        DispatchQueue.main.async {
            self.isConnected = false
            self.connectionError = "Disconnected"
            self.addErrorLog("WebSocketが切断されました")
        }
    }
}



struct IPAddressInputView: View {
    @State private var ipAddress = ""
    @State private var port = ""
    @ObservedObject var viewModel = WebSocketViewModel()

    var body: some View {
        if viewModel.isConnected {
            ARViewContainer()
                .edgesIgnoringSafeArea(.all)
                .onAppear {
                    // WebSocket接続成功時にデバッグ情報を出力
                    print("IPAddressInputView: WebSocket is connected, showing ARViewContainer")
                }
        } else {
            VStack {
                if let error = viewModel.connectionError {
                    Text("Error: \(error)")
                        .foregroundColor(.red)
                        .onAppear {
                            // 接続エラー発生時にデバッグ情報を出力
                            print("IPAddressInputView: Connection error: \(error)")
                        }
                }

                Text("Enter IP Address:")
                    .font(.headline)
                TextField("192.168.1.1", text: $ipAddress)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                Text("Enter Port Number:")
                    .font(.headline)
                TextField("8080", text: $port)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()

                Button("Connect") {
                    print("IPAddressInputView: Connect button pressed with IP: \(ipAddress), Port: \(port)")
                    viewModel.connect(address: ipAddress, port: port)
                    viewModel.sendMessage("Connected")
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)

                ScrollView {
                    Text(viewModel.errorLog)
                        .foregroundColor(.gray)
                        .padding()
                        .background(Color.black.opacity(0.1))
                        .cornerRadius(10)
                }
                .frame(maxHeight: 150)
            }
            .padding()
        }
    }
}




@main
struct VisionPointerApp: App {
    @StateObject private var webSocketViewModel = WebSocketViewModel()
    
    init() {
        print("VisionPointerApp: Application initialized")
    }
    
    var body: some Scene {
        WindowGroup {
            IPAddressInputView(viewModel: webSocketViewModel)
                .environmentObject(webSocketViewModel)
                .onAppear {
                    print("VisionPointerApp: IPAddressInputView appeared")
                }
        }
    }
}
