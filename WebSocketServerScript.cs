using UnityEngine;
using WebSocketSharp;
using WebSocketSharp.Server;
using System.Net;

// This script will create a WebSocket server when attached to a GameObject
public class WebSocketServerScript : MonoBehaviour
{
    private WebSocketServer server;

    void Start()
    {
        // Get the local IP address
        string localIpAddress = GetLocalIPAddress();

        // Initialize the WebSocket server on port 8080
        server = new WebSocketServer($"ws://{localIpAddress}:8080");

        // Add a WebSocket service for handling connections at the "/" endpoint
        server.AddWebSocketService<SocketHandler>("/");

        // Start the WebSocket server
        server.Start();

        Debug.Log($"WebSocket server started on ws://{localIpAddress}:8080");
    }

    void OnDestroy()
    {
        // Stop the WebSocket server when the object is destroyed
        server.Stop();
    }

    // この部分が追加のメソッドです
    private string GetLocalIPAddress()
    {
        var host = Dns.GetHostEntry(Dns.GetHostName());
        foreach (var ip in host.AddressList)
        {
            if (ip.AddressFamily == System.Net.Sockets.AddressFamily.InterNetwork)
            {
                return ip.ToString();
            }
        }
        throw new System.Exception("Local IP Address Not Found!");
    }
}

// This class will handle the incoming messages from app
public class SocketHandler : WebSocketBehavior
{
    protected override void OnMessage(MessageEventArgs e)
    {
        // Log the received message from the device
        Debug.Log("Message from device: " + e.Data);
    }
}
