import React from 'react';
import ReactDOM from 'react-dom';
import App from './App.jsx';
import {BrowserRouter} from 'react-router-dom'; //how import ok
import detectEthereumProvider from '@metamask/detect-provider';
import Web3 from 'web3';

async function startSynaroll() {
  
  window.listener = new Web3(new Web3.providers.WebsocketProvider("wss://speedy-nodes-nyc.moralis.io/299d00a33698535612f10923/polygon/mumbai/ws"));

const provider = await detectEthereumProvider({
    mustBeMetaMask: true
  })

  window.eprovider = provider;


  if(provider) {
    window.rweb3 = new Web3(provider); //inject web3 with the provider (window.ethereum)
  }
}

startSynaroll();



ReactDOM.render(
  <BrowserRouter>
    <App/>
  </BrowserRouter>,
  document.getElementById('root')
);



// (async() => {
//   handleChain(await window.ethereum.request({ method: 'eth_chainId' }))
//   handleAcc(await window.ethereum.request({method: 'eth_requestAccounts'}))
// })();

// window.ethereum.on('chainChanged', (_chainId) => {
//     handleChain(_chainId)
// });

// window.ethereum.on('accountsChanged', (accounts) => {
//   handleAcc(accounts)
// });
  
// function handleChain(id){  
//    if(id != 0x13881) {
//   if(document.getElementById('placebet')){
//    document.getElementById('placebet').disabled = true;
//   }
//    document.getElementById('connect').innerHTML = 'Switch Network';
//   }
//    if(id == 0x13881) {
//     if(document.getElementById('placebet')){
//     document.getElementById('placebet').disabled = false;
//     }
//     (async() => {
//       handleAcc(await window.ethereum.request({ method: 'eth_accounts' }))
//     })();
//   }
// }

// function handleAcc(acc) {
//   if(acc[0]) {
//     document.getElementById('connect').innerHTML = 'Connected';
//   }

//   if(!acc[0]) {
//     document.getElementById('connect').innerHTML = 'Connect';
//   }
// }
