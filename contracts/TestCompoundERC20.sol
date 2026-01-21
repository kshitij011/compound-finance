// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "./interfaces/compound.sol";

contract TestCompoundERC20{
    IERC20 public token;
    // Token you will get back when you supply tokens.
    CErc20 public cToken;

    constructor(address _token, address _cToken) {
        token = IERC20(_token);
        cToken = CErc20(_cToken);
    }

    function supply(uint _amount) external {
        token.transferFrom(msg.sender, address(this), _amount);
        token.approve(address(cToken), _amount);

        // this transfers tokens from this contract to cToken's contract and mint's cTokens on this address.
        // mint function returns 0 if the call was sucessful, if not 0, there was an error executing this function.
        require(cToken.mint(_amount) == 0, "mint failed!");
    }

    function getCTokenBalance() external view returns (uint) {
        return cToken.balanceOf(address(this));
    }

    // this is not a view function, to get values you have to pay gas fees, to avoide it, use static call
    function getInfo() external returns(uint exchangeRate, uint supplyRate) {
        // Amount of current exchange rate from cToken to underlying token.
        exchangeRate = cToken.exchangeRateCurrent();

        // Interest rate on supplying the tokens.
        supplyRate = cToken.supplyRatePerBlock();
    }

    function estimateBalanceOfUnderlying() external returns (uint) {
        uint cTokenBal = cToken.balanceOf(address(this));
        uint exchangeRate = cToken.exchangeRateCurrent();
        uint decimals = 8;
        uint cTokenDecimals = 8;

        return(cTokenBal * exchangeRate) / 10 ** (18 + decimals - cTokenDecimals);
    }

    function balanceOfUnderlying() external returns(uint) {
        return cToken.balanceOfUnderlying(address(this));
    }

    function redeem(uint _cTokenAmount) external {
        require(cToken.redeem(_cTokenAmount) == 0, "redeem failed!");
    }
}