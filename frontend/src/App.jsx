import React, { useState } from "react";
import { createRoot } from "react-dom/client";
import { BrowserProvider } from "ethers";

function App() {
  const [account, setAccount] = useState("");
  const [status, setStatus] = useState("Wallet not connected");

  async function connectWallet() {
    try {
      if (!window.ethereum) {
        setStatus("No injected wallet detected");
        return;
      }

      const provider = new BrowserProvider(window.ethereum);
      const signer = await provider.getSigner();
      const address = await signer.getAddress();

      setAccount(address);
      setStatus("Wallet connected");
    } catch (error) {
      setStatus(error.message || "Connection failed");
    }
  }

  return (
    <main style={{ maxWidth: 920, margin: "40px auto", fontFamily: "Arial, sans-serif" }}>
      <h1>Blockchain Portfolio DApp Scaffold</h1>
      <p>
        Minimal front-end shell for connecting a browser wallet and wiring contract calls
        to the Solidity examples in this repository.
      </p>

      <button onClick={connectWallet}>Connect Wallet</button>

      <section style={{ marginTop: 24 }}>
        <strong>Status:</strong> {status}
      </section>

      {account && (
        <section style={{ marginTop: 12 }}>
          <strong>Account:</strong> {account}
        </section>
      )}

      <section style={{ marginTop: 32 }}>
        <h2>Suggested Modules</h2>
        <ul>
          <li>Escrow: approve and release milestones</li>
          <li>Prediction market: create, buy, resolve, claim</li>
          <li>Vault: approve token, deposit, withdraw after lock</li>
        </ul>
      </section>
    </main>
  );
}

createRoot(document.getElementById("root")).render(<App />);
