import WalletConnect from "@walletconnect/client";
import QRCodeModal from "@walletconnect/qrcode-modal";


const connector = new WalletConnect({
    bridge: "https://bridge.walletconnect.org", 
    qrcodeModal: QRCodeModal,
});
connector.createSession



function App() {
  return (
    <div className="app"> 
      <header>{<Header/>}</header>
      <Routes>
        <Route path="/roll" element={<Roll/>} />
        <Route path="/home" element={<Home/>} />
        
      </Routes>
    </div>
  ); 
}

export default App;
