import React from 'react';
import './roll.css';
import ABI from './ABI.json';
import loading from '../svgs/loading.svg';  
import { calculateWin, setGasParams } from '../utils.js';

function Roll() {
  return (
        <div className='divbet'>
          <label id='winAmt'>You might win 0.00 MATIC.</label>
          <input type="range" id="perc" max="95" min="5" onInput={() => {document.getElementById('winAmt').innerHTML = `You might win ${calculateWin(document.getElementById('amount').value, document.getElementById('perc').value, 100)} MATIC.`}}></input>
          <input type="text" id="amount" name="amount" placeholder='Enter amount' onKeyUp={() => {document.getElementById('winAmt').innerHTML = `You might win ${calculateWin(document.getElementById('amount').value, document.getElementById('perc').value, 100)} MATIC.`}}></input>
          <button onClick={() => {callContract(document.getElementById('perc').value, 100)}} id='placebet'>Place Bet</button>
          <img id="betloading" src={loading} />
        </div>


  )
}

var syncontract;

window.addEventListener('load',
  async function () {
    syncontract = new window.rweb3.eth.Contract(ABI, '0xabAa16bA02560e9494467581De22d5904C91d2A3')
    const sylisten = new window.listener.eth.Contract(ABI, '0xabAa16bA02560e9494467581De22d5904C91d2A3')
    sylisten.events.GameEnded({filter: {player: await getAccount()}}, (err, events)=>{
      document.getElementById('betloading').style.display = 'none';

      if(events.returnValues.outcome < events.returnValues.perc) { console.log(`You won the game ${events.returnValues.gameId}`) }

      else{ console.log(`You lost the game ${events.returnValues.gameId}`) }
    }
  )
}, false);

async function getAccount(){ 
  var r = await window.eprovider.request({method: 'eth_accounts'}).then(accs => accs[0])
  console.log(r)
  return r;
}

async function callContract(perc, mod) {
  const amount = document.getElementById('amount').value;

  if(isNaN(amount) || amount < 2) { return alert('Minimum bet amount is 2 MATIC.') }

  const toHex = num => (num).toString(16).toUpperCase();

  var datab = window.rweb3.eth.abi.encodeFunctionCall({
      name: 'createSoloGame',
      type: 'function',
      inputs: [{
          type: 'uint256',
          name: '_percentage'
      }, {
        type: 'uint256',
        name: '_mod'
      }]
  }, [perc, mod]);

  var transactionParameters = {
    to: '0xabAa16bA02560e9494467581De22d5904C91d2A3',
    from: await getAccount(),
    value: '0x' + toHex(amount * 1000000000000000000),
    data: datab,
  };

  var call = await setGasParams(transactionParameters);

  if(call.code === -32603) {
    return alert(call.data.message);
  }

  try {

  syncontract.methods.createSoloGame(perc, mod).send(transactionParameters).on('receipt', function(receipt){
    console.log(`Transaction confirmed. GameID: ${receipt.events.GameStarted.returnValues.gameId}`)
  })

  }

  catch(err) { if(err.code === 4001) { document.getElementById('betloading').style.display = 'block'; return; } }

}


const onKeyPress = (e: any) => { if (e.which == 13) { callContract(document.getElementById('perc').value, 100) }};


export default Roll