// SPDX-License-Identifier: MIT
pragma solidity ^0.8;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "./interfaces/compound.sol";

contract TestBorrowRepay{

  IERC20 public token;
  CErc20 public cToken;

  constructor(address _token, address _cToken) {
    token = IERC20(_token);
    cToken = CErc20(_cToken);
  }

  // borrow and repay //
  Comptroller public comptroller =
    Comptroller(0x3d9819210A31b4961b30EF54bE2aeD79B9c9Cd3B);

  PriceFeed public priceFeed = PriceFeed(0x922018674c12a7F0D394ebEEf9B58F186CdE13c1);

  // getting collateral factor
  function getCollateralFactor() external view returns(uint) {
    // isListed returns if the token exists in the pool
    // colFactor returns the collateral factor to know how much tokens will we get.
    // isComped tells if the token is eligible to get COMP rewards.
    (bool isListed, uint colFactor, bool isComped) = comptroller.markets(
        address(cToken)
    );
    return colFactor;
  }

  // account liquidity - calculate how much can I borrow?
  function getAccountLiqiudity() external view returns(uint liquidity, uint shortfall){
    // error, returns zero if there was no error in execution.
    // liquidity, the amount of funds that we can borrow in USDC (scaled up to 10**18)
    // shortfall if > 0, our borrow is subject to liquidation. (You borrowed over limit)
    (uint error, uint _liquidity, uint _shortfall) = comptroller.getAccountLiquidity(address(this));
    require(error == 0, "error");
    return(_liquidity, _shortfall);
  }

  // open price feed - USD price of token to borrow
  function getPriceFeed(address _cToken) external view returns(uint) {
    return priceFeed.getUnderlyingPrice(_cToken);
  }

  // enter market and borrow the token.
  function borrow(address _cTokenToBorrow, uint _decimals) external {
    // steps to borrow tokens:
    // 1. enter market first
    address[] memory cTokens = new address[](1);
    cTokens[0] = address(cToken);
    uint[] memory errors = comptroller.enterMarkets(cTokens);
    require(errors[0] == 0, "comptroller.enterMarkets failed!");
    // 2. check liquidity
    (uint error, uint liquidity, uint shortfall) = comptroller.getAccountLiquidity(address(this));
    require(error == 0, "error");
    require(shortfall == 0, "shortfall > 0");
    require(liquidity > 0, "liquidity = 0");

    // 3. calculate max borrow
    uint price = priceFeed.getUnderlyingPrice(_cTokenToBorrow);
    uint maxBorrow = (liquidity * (10 ** _decimals)) / price;
    require(maxBorrow > 0, "max borrow = 0");

    // 4. borrow 50% of the max amount
    uint amount = (maxBorrow*50) / 100;
    require(CErc20(_cTokenToBorrow).borrow(amount) == 0, "borrow failed!");
  }

  // borrowed balance(includes interest) (not a view function, so call it using static call)
  function getBorrowedBalance(address _cTokenBorrowed) public returns(uint) {
    return CErc20(_cTokenBorrowed).borrowBalanceCurrent(address(this));
  }

  // borrow rate
  function getBorrowRatePerBlock(address _cTokenBorrowed) external view returns (uint) {
    // scaled up by 1e18
    return CErc20(_cTokenBorrowed).borrowRatePerBlock();
  }

  // repay
  function repay(address _tokenBorrowed, address _cTokenBorrowed, uint _amount) external{
    IERC20(_tokenBorrowed).approve(_cTokenBorrowed, _amount);
    require(CErc20(_cTokenBorrowed).repayBorrow(_amount) == 0, "repay failed!");
  }
}