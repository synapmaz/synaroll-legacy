// SPDX-License-Identifier: MIT

pragma solidity 0.8.7;

import "@chainlink/contracts/src/v0.8/VRFConsumerBase.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract Synaroll is VRFConsumerBase, ReentrancyGuard {  
    address private owner = 0xF2f99c75d12cE7D54bE36942780C958934B5ff49;

    bytes32 public keyHash = 0x6e75b569a01ef56d18cab6a8e71e6600d6ce853834d4a5748b720d06f878b3a4;
    uint256 public chainlinkFee = 100000000000000;
    
    uint public estimatedBets;
    
    uint taxPercent = 1;
    
    uint256 public gameCount = 0;
    
    uint constant percmax = 100;
    
    uint constant maxAmount = 10000 ether;
    
    mapping(uint => Game) public games;
    
    mapping(bytes32 => uint) public requestIds;
    
    modifier ownerOnly() {
        require(msg.sender == owner, "You are not the owner");
        _;
    }
    
    fallback() external payable {}
    receive() external payable {}
    
    event GameStartedMulti(uint indexed gameId, address indexed player1, address indexed player2, uint amount);
    event GameEndedMulti(uint indexed gameId, address indexed player1, address indexed player2, uint amount, uint8 player1outcome, uint8 player2outcome, address winner);
    
    event GameStarted(uint indexed gameId, address indexed player, uint amount,uint8 mod, uint8 perc);
    event GameEnded(uint indexed gameId, address indexed player, uint amount, uint8 mod, uint8 perc, uint8 outcome);
    
    constructor() 
        VRFConsumerBase(
            0x8C7382F9D8f56b33781fE506E897a4F1e2d17255, // VRF Coordinator
            0x326C977E6efc84E512bB9C30f76E30c160eD06FB  // LINK Token
        )
    {
        keyHash = 0x6e75b569a01ef56d18cab6a8e71e6600d6ce853834d4a5748b720d06f878b3a4;
        chainlinkFee = 100000000000000; // 0.1 LINK (Varies by network)
    }

    struct Game {
        uint amount;
        uint winAmount;
        bool isEnded;
        uint perc;
        uint mod;
        address payable player;
        address payable player2;
        bytes32 player1id;
        bytes32 player2id;
        uint player1random;
        uint player2random;
        bool isMulti;
    }
    
    constructor() VRFConsumerBase(VRF_COORDINATOR, LINK_TOKEN) public {}

    function createGame() external payable nonReentrant returns(uint) {
        uint amount = msg.value;
        uint winAmt = amount * 2 - amount / 100 * taxPercent;
        require(estimatedBets + winAmt <= address(this).balance, "Insufficient funds on contract to create bet");
        require(LINK.balanceOf(address(this)) >= chainlinkFee * 2, "Not enough LINK to process bet");
        require(msg.value >= 2000000000000000000 && msg.value <= maxAmount, "Minimum bet amount is 2 MATIC");
        
        gameCount ++;
        estimatedBets += winAmt;
        
        games[gameCount] = Game({ 
            amount: amount,
            winAmount: winAmt,
            perc: 0,
            mod: 37,
            isEnded: false,
            player: payable(msg.sender),
            player2: payable(0x0000000000000000000000000000000000000000),
            player1id: 0, 
            player2id: 0,
            player1random: 0,
            player2random: 0,
            isMulti: true
        });
        
        return gameCount;
    }
    
    function createSoloGame(uint _percentage, uint _mod) external payable nonReentrant returns(uint) {
        uint amount = msg.value;
        uint winAmt = calculateWin(amount, _percentage, _mod);
        
        require(estimatedBets + winAmt <= address(this).balance, "Insufficient funds on contract to create bet");
        require(LINK.balanceOf(address(this)) >= chainlinkFee, "Not enough LINK to process bet");
        require(msg.value >= 2000000000000000000, "Minimum bet amount is 2 MATIC");
        require(_percentage >= 5 && _percentage < _mod && _mod <= percmax, "Winning percentage not in range");
        
        bytes32 requestId = requestRandomness(keyHash, chainlinkFee);
        estimatedBets += winAmt;
        gameCount ++;
        requestIds[requestId] = gameCount;
        games[gameCount] = Game({
            amount: amount,
            perc: _percentage,
            winAmount: winAmt,
            mod: _mod,
            isEnded: false,
            player: payable(msg.sender),
            player2: payable(0x0000000000000000000000000000000000000000),
            player1id: requestId, 
            player2id: 0,
            player1random: 0,
            player2random: 0,
            isMulti: false
        });
        
        emit GameStarted(gameCount, msg.sender, msg.value, uint8(_mod), uint8(_percentage));
        
        return gameCount;
    }
    
    function joinGame(uint gameID) external payable nonReentrant {
        Game storage game = games[gameID];
        address payable player1 = game.player;
        address payable player2 = game.player2;
        uint amount = game.amount;
        require(amount > 0 && msg.sender != player1 && msg.value == amount && game.isEnded == false && player2 == payable(0x0000000000000000000000000000000000000000), "You cannot join this game");
        game.player2 = payable(msg.sender);
        bytes32 requestId = requestRandomness(keyHash, chainlinkFee);
        bytes32 requestId2 = requestRandomness(keyHash, chainlinkFee);
        game.player1id = requestId;
        game.player2id = requestId2;
        requestIds[requestId] = gameID;
        requestIds[requestId2] = gameID;
        
        emit GameStartedMulti(gameID, player1, player2, amount);
    }
        
    function fulfillRandomness(bytes32 requestId, uint256 randomness) internal override {
        finishGame(requestId, randomness);
    }    
    
    function calculateWin(uint _betAmount, uint _winPercent, uint _mod) private view returns(uint) {
        uint edge = _betAmount / 1000 ether;
        uint calc = _betAmount / 100 * (taxPercent + edge);
        return (_betAmount - calc) * _mod / _winPercent;
    }
    
    function finishGame(bytes32 requestId, uint256 random) internal nonReentrant {
        uint gameid = requestIds[requestId];
        Game storage game = games[gameid];
        address payable player1 = game.player;
        address payable player2 = game.player2;
        bytes32 player1id = game.player1id;
        bytes32 player2id = game.player2id;
        uint winAmount = game.winAmount;
        uint mod = game.mod;
        uint perc = game.perc;
        bool isMulti = game.isMulti;
        require(mod > 0, "Bet doesnt exist");
        require(game.isEnded == false, "Bet is finished already");
        
        if(isMulti == false) {
            if(requestId == player1id) {
                game.player1random = (random % mod) + 1;
            }
            
            if(game.player1random > 0) {
                if(game.player1random < perc) {
                    player1.transfer(winAmount);
                }
                emit GameEnded(gameid, player1, game.amount, uint8(mod), uint8(perc), uint8(game.player1random));
            }

            game.isEnded = true;    
            estimatedBets -= winAmount;
        }
        
        if(isMulti == true) {
            
        if(requestId == player1id && game.player1random == 0) {
            game.player1random = (random % 37) + 1;
        }
        if(requestId == player2id && game.player2random == 0){ 
        game.player2random = (random % 37) + 1;
        } 
        
        if(game.player1random > 0 && game.player2random > 0) {
            
            if(game.player1random > game.player2random) {
                player1.transfer(winAmount);
                emit GameEndedMulti(gameid, player1, player2, game.amount, uint8(game.player1random), uint8(game.player2random), player1);
            } 
            
            if(game.player2random > game.player1random) {
                player2.transfer(winAmount);
                emit GameEndedMulti(gameid, player1, player2, game.amount, uint8(game.player1random), uint8(game.player2random), player2);
            }
            
            game.isEnded = true;
            estimatedBets -= winAmount;
        }
        
        if(game.player1random == game.player2random) {
            game.isEnded = false;
            bytes32 _requestId = requestRandomness(keyHash, chainlinkFee);
            bytes32 _requestId2 = requestRandomness(keyHash, chainlinkFee);
            game.player1id = _requestId;
            game.player2id = _requestId2;
            requestIds[_requestId] = gameid;
            requestIds[_requestId2] = gameid;
            estimatedBets += winAmount;
        }
        
    }
}
    
    function withdrawFunds(address payable _to, uint _fundAmount) external ownerOnly { 
        require(address(this).balance - _fundAmount >= estimatedBets, "Not enough funds to withdraw.");
        _to.transfer(_fundAmount);
    }
    
    function withdrawToken(IERC20 token, address to, uint256 amount) external ownerOnly{
        token.transfer(to, amount);
    }
    
    function getBalance() external view returns(uint) {
        return address(this).balance - estimatedBets;
    }
    
    function setLinkFee(uint _chainlinkFee) external ownerOnly {
        chainlinkFee = _chainlinkFee;
    }
    
    function setKeyHash(bytes32 _hash) external ownerOnly {
        keyHash = _hash;
    }
    
    function setTax(uint percent) external ownerOnly { 
        taxPercent = percent;
    }
    
    function transferOwnership(address newOwner) external ownerOnly {
        owner = newOwner;
    }
}   