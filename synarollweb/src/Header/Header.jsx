import React from 'react'
import './Header.css'
import {Nav, NavLink, Bars, NavMenu, NavBtn, NavBtnLink} from './HeaderElements';

const Header = () => {
  return (
      <>
        <Nav>
          <NavLink to="/">
            <h1>Synaroll</h1>
          </NavLink>
          <Bars/>
          <NavMenu>
            <NavLink to="/roll">Roll</NavLink>
            <NavLink to="/bogdan">Dice</NavLink>
            <NavLink to="/roll">mumbai</NavLink>
          </NavMenu>
          <NavBtn>
            <button onClick={() => connect()}>Connect</button>
          </NavBtn>
        </Nav>
      </>
  )
}
export default Header;

function connect() {
window.eprovider
    .request({ method: 'eth_requestAccounts' })
    .catch((err) => {
      if (err.code === 4001) {
        alert('Please connect your MetaMask account.');
      } else {
        console.error(err); 
      }
  });
    // const params = [{
    //   chainId: '0x89',
    //   chainName: 'Polygon Mainnet',
    //   nativeCurrency: {
    //     name: 'MATIC',
    //     symbol: 'MATIC',
    //     decimals: 18
    //   },
    //   rpcUrls: ['https://polygon-rpc.com'],
    //   blockExplorerUrls: ['https://polygonscan.com']
    // }]
  
    // window.ethereum.request({ method: 'wallet_addEthereumChain', params })
    //   .then(() => console.log('Success'))
    //   .catch((error: Error) => console.log("Error", error.message))
}
