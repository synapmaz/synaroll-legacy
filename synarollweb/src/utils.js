export async function setGasParams(transactionObject){
try{
    transactionObject.gasPrice = await window.eprovider.request({method: 'eth_gasPrice'});
    transactionObject.gas = await window.eprovider.request({method: 'eth_estimateGas', params: [transactionObject]});
    }
    catch(err){ if(err.code === -32603) {
      return err;
    }
}
return true;
}

export function calculateWin(betAmount, winPercent, mod) { 
    var edge = Math.trunc(betAmount / 1000)
    var taxPercent = 1
    var calc = betAmount / 100 * (taxPercent + edge);
    var result = (betAmount - calc) * mod / winPercent;
    return result.toFixed(2);
}