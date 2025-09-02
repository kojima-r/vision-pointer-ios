//
//  ViewController.swift
//  visionPointer
//
//  Created by Noah Miyabayashi on 2024/08/15.
//

import UIKit
import ARKit
import RealityKit
import SceneKit
import CoreLocation
import SwiftUI

// integrate UIKit VC into SwiftUI
struct ARViewContainer: UIViewControllerRepresentable {
    func updateUIViewController(_ uiViewController: ARViewController, context: Context) {}
    
    @EnvironmentObject var webSocketViewModel: WebSocketViewModel
        
    func makeUIViewController(context: Context) -> ARViewController {
        let viewController = ARViewController()
        viewController.viewModel = webSocketViewModel
        return viewController
    }
}

// VC programmed with UIKit
class ARViewController: UIViewController, ARSCNViewDelegate, ARSessionDelegate {
    
    var sceneView: ARSCNView!
    var lastNode: SCNNode?
    var alertLabel: UILabel!
    var statsLabel: UILabel!
    var viewModel = WebSocketViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        print("ARViewController: viewDidLoad called")
        
        // Initialize ARSCNView
        sceneView = ARSCNView(frame: self.view.frame)
        self.view.addSubview(sceneView)
        
        // Set the view's delegate
        sceneView.delegate = self
        sceneView.session.delegate = self
        sceneView.scene = SCNScene()
        
        addReturnButton()
        addStatsLabel()
        
        alertLabel = UILabel(frame: CGRect(x: 0, y: self.view.frame.height-150, width: self.view.frame.width, height: 50))
        alertLabel.backgroundColor = .red
        alertLabel.text = "ピンは4つまでにしてください"
        alertLabel.textColor = .white
        alertLabel.alpha = 0
        view.addSubview(alertLabel)
        
        print("ARViewController: UI components added")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        print("ARViewController: viewWillAppear called")
        
        // Create a session configuration
        let configuration = ARWorldTrackingConfiguration()
        configuration.planeDetection = .vertical
        configuration.isLightEstimationEnabled = true
        configuration.environmentTexturing = .automatic
        
        print("ARViewController: ARWorldTrackingConfiguration created")
        
        sceneView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
        
        print("ARViewController: ARSession started")
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        print("ARViewController: viewWillDisappear called")
        
        // Pause the view's session
        sceneView.session.pause()
        
        print("ARViewController: ARSession paused")
    }
    
    func addReturnButton() {
        let button = UIButton(frame: CGRect(x: self.view.frame.width-75, y: 50, width: 50, height: 50))
        button.setImage(UIImage(systemName: "arrow.counterclockwise.circle.fill"), for: .normal)
        button.tintColor = .lightGray
        button.backgroundColor = .white
        button.layer.cornerRadius = 25
        button.imageView?.contentMode = .scaleAspectFit
        button.contentHorizontalAlignment = .fill
        button.contentVerticalAlignment = .fill
        button.addTarget(self, action: #selector(removeLastNode), for: .touchUpInside)
        view.addSubview(button)
        
        print("ARViewController: Return button added")
    }
    
    func showAlert() {
        print("ARViewController: showAlert called")
        
        UIView.animate(withDuration: 0.3, animations: {
            self.alertLabel.alpha = 1
        }) { _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                UIView.animate(withDuration: 0.3) {
                    self.alertLabel.alpha = 0
                }
            }
        }
    }
    
    func addStatsLabel() {
        statsLabel = UILabel(frame: CGRect(x: 0, y: self.view.frame.height-100, width: self.view.frame.width, height: 100))
        statsLabel.backgroundColor = .gray
        statsLabel.numberOfLines = 3
        view.addSubview(statsLabel)
        
        print("ARViewController: Stats label added")
    }
    
    func session(_ session: ARSession, didUpdate frame: ARFrame) {
        print("ARViewController: ARSession didUpdate called")
        
        let transform = frame.camera.transform
        let angles = getAngles(from: transform)
        let centroid = calculateCentroid(of: points)
        if let deviceRelativePosition = getDevicePositionRelativeToCentroid(session: sceneView.session, centroid: centroid) {
            statsLabel.text = ("Pitch: \(round(angles.pitch*1000)/1000), Roll: \(round(angles.roll*1000)/1000), Yaw: \(round(angles.yaw*1000)/1000)\nDevice position relative to centroid:\nx: \(round(deviceRelativePosition.x*1000)/1000),y: \(round(deviceRelativePosition.y*1000)/1000),z:  \(round(deviceRelativePosition.z*1000)/1000)")
            
            let messageToUnity = ("Pitch: \(angles.pitch), Roll: \(angles.roll), Yaw: \(angles.yaw), Device position relative to centroid: x: \(deviceRelativePosition.x), y: \(deviceRelativePosition.y), z:  \(deviceRelativePosition.z)")
            print("ARViewController: Sending message to Unity: \(messageToUnity)")
            viewModel.sendMessage(messageToUnity)
        }
    }
    
    func getAngles(from transform: simd_float4x4) -> (pitch: Float, roll: Float, yaw: Float) {
        let pitch = asin(-transform.columns.2.y)
        let roll = atan2(transform.columns.2.x, transform.columns.2.z)
        let yaw = atan2(transform.columns.0.y, transform.columns.1.y)
        print("ARViewController: Angles calculated - pitch: \(pitch), roll: \(roll), yaw: \(yaw)")
        return (pitch, roll, yaw)
    }
    
    func renderer(_ renderer: SCNSceneRenderer, didAdd node: SCNNode, for anchor: ARAnchor) {
        print("ARViewController: renderer didAdd called for anchor")
        
        guard let planeAnchor = anchor as? ARPlaneAnchor, planeAnchor.alignment == .vertical else {
            print("ARViewController: Anchor was not vertical")
            return
        }
        
        let planeNode = createPlaneNode(planeAnchor: planeAnchor)
        node.addChildNode(planeNode)
        
        print("ARViewController: Plane node added")
    }
    
    func createPlaneNode(planeAnchor: ARPlaneAnchor) -> SCNNode {
        print("ARViewController: Creating plane node")
        
        let planeGeometry = SCNPlane(width: CGFloat(planeAnchor.extent.x), height: CGFloat(planeAnchor.extent.z))
        planeGeometry.materials.first?.diffuse.contents = UIColor.lightGray.withAlphaComponent(0.7)
        
        let planeNode = SCNNode(geometry: planeGeometry)
        planeNode.eulerAngles.x = -.pi / 2
        
        return planeNode
    }
    
    var points: [simd_float3] = []
    var nodes: [SCNNode] = []
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: sceneView)
        print("ARViewController: Touch began at location: \(location)")
        
        addTouchIndicator(at: location)
        
        guard let query = sceneView.raycastQuery(from: location, allowing: .estimatedPlane, alignment: .vertical) else {
            print("ARViewController: Raycast query failed")
            return
        }
        
        let results = sceneView.session.raycast(query)
        if let firstResult = results.first {
            if nodes.count < 4 {
                addPin(at: firstResult)
            } else {
                showAlert()
            }
        }
    }
    
    func addTouchIndicator(at location: CGPoint) {
        print("ARViewController: Adding touch indicator at location: \(location)")
        
        let touchIndicator = UIView(frame: CGRect(x: location.x - 10, y: location.y - 10, width: 25, height: 25))
        touchIndicator.layer.cornerRadius = 12.5
        touchIndicator.backgroundColor = UIColor.blue.withAlphaComponent(0.5)
        sceneView.addSubview(touchIndicator)
        
        UIView.animate(withDuration: 2.0, animations: {
            touchIndicator.alpha = 0
        }, completion: { _ in
            touchIndicator.removeFromSuperview()
        })
    }
    
    func addPin(at hitResult: ARRaycastResult) {
        print("ARViewController: Adding pin at hitResult: \(hitResult)")
        
        let pinNode = SCNNode(geometry: SCNSphere(radius: 0.015))
        pinNode.geometry?.firstMaterial?.diffuse.contents = UIColor.red
        pinNode.eulerAngles.x = .pi / 2
        
        let hitPosition = simd_float3(
            x: hitResult.worldTransform.columns.3.x,
            y: hitResult.worldTransform.columns.3.y,
            z: hitResult.worldTransform.columns.3.z
        )
        
        nodes.append(pinNode)
        pinNode.position = SCNVector3(hitPosition)
        sceneView.scene.rootNode.addChildNode(pinNode)
        points.append(hitPosition)
        
        print("ARViewController: Pin added at position: \(hitPosition)")
    }
    
    func calculateCentroid(of points: [simd_float3]) -> simd_float3 {
        print("ARViewController: Calculating centroid of points")
        
        let sum = points.reduce(simd_float3(0, 0, 0), +)
        return sum / Float(points.count)
    }
    
    func getCurrentDevicePosition(session: ARSession) -> simd_float4? {
        print("ARViewController: Getting current device position")
        
        guard let currentFrame = session.currentFrame else {
            print("ARViewController: Current frame not available")
            return nil
        }
        return currentFrame.camera.transform.columns.3
    }
    
    func getDevicePositionRelativeToCentroid(session: ARSession, centroid: simd_float3) -> simd_float3? {
        print("ARViewController: Getting device position relative to centroid")
        
        guard let devicePosition = getCurrentDevicePosition(session: session) else {
            print("ARViewController: Device position not available")
            return nil
        }
        
        let devicePositionVec3 = simd_float3(x: devicePosition.x, y: devicePosition.y, z: devicePosition.z)
        
        return devicePositionVec3 - centroid
    }
    
    @objc func removeLastNode() {
        print("ARViewController: Remove last node called")
        
        if !nodes.isEmpty && !points.isEmpty {
            nodes.popLast()?.removeFromParentNode()
            points.removeLast()
            print("ARViewController: Last node removed")
        } else {
            print("ARViewController: No nodes to remove")
        }
        
        print("ARViewController: Remaining nodes: \(nodes), remaining points: \(points)")
    }
}
