//
//  ContentView.swift
//  ios-wasmtime
//
//

import SwiftUI
import os.log

struct ContentView: View {
    @State private var isRunning = false
    @State private var result = ""
    @State private var counter = 0
    @State private var isCounterRunning = false
    private let logger = Logger(subsystem: "com.example.ios-wasmtime", category: "WasmRuntime")
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            
            Text("WASM Runtime Test")
                .font(.title)
            
            VStack(spacing: 10) {
                Text("Counter: \(counter)")
                    .font(.headline)
                    .foregroundColor(isCounterRunning ? .green : .gray)
                
                Button(action: {
                    if isCounterRunning {
                        stopCounter()
                    } else {
                        startCounter()
                    }
                }) {
                    Text(isCounterRunning ? "Stop Counter" : "Start Counter")
                        .padding()
                        .background(isCounterRunning ? Color.red : Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
            
            Button(action: {
                runWasmPlugin()
            }) {
                HStack {
                    if isRunning {
                        ProgressView()
                            .scaleEffect(0.8)
                    }
                    Text(isRunning ? "Running..." : "Run WASM Plugin")
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            .disabled(isRunning)
            
            if !result.isEmpty {
                Text("Result: \(result)")
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding()
    }
    
    private func runWasmPlugin() {
        logger.info("🚀 Starting WASM plugin execution")
        
        guard let wasmPath = Bundle.main.path(forResource: "wasmtime_plugin_component", ofType: "wasm") else {
            let errorMsg = "Could not find WASM file in bundle"
            logger.error("❌ \(errorMsg)")
            result = "Error: \(errorMsg)"
            return
        }
        
        logger.info("📁 Found WASM file at path: \(wasmPath)")
        
        isRunning = true
        result = ""
        
        Task { @MainActor in
            do {
                logger.info("🔄 Calling Rust main function with WASM path")
                
                await main(wasmPath: wasmPath)
                
                logger.info("✅ Rust main function completed successfully")
                
                result = "WASM plugin executed successfully!"
                isRunning = false
            } catch {
                logger.error("❌ Error executing WASM plugin: \(error.localizedDescription)")
                
                result = "Error: \(error.localizedDescription)"
                isRunning = false
            }
        }
    }
    
    private func startCounter() {
        logger.info("🔄 Starting background counter task")
        isCounterRunning = true
        
        Task { @MainActor in
            
            while isCounterRunning {
                counter += 1
                logger.debug("⏱️ Counter tick: \(counter) on MainActor")
                
                try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
            }
            logger.info("⏹️ Counter task stopped")
        }
    }
    
    private func stopCounter() {
        logger.info("🛑 Stopping counter")
        isCounterRunning = false
    }
}

#Preview {
    ContentView()
}
