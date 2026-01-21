import { expect } from "chai";
import hre from "hardhat";
const { ethers, network } = hre;

const WBTC = "0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599";
// compound wbtc (that it mints when someone supplies wbtc)
const CWBTC = "0xccF4429DB6322D5C611ee964527D42E5d685DD6a";

const WBTC_WHALE = "0x28c6c06298d514db089934071355e5743bf21d60";

describe("Compound - supply redeem", function () {
    let testCompoundContract;
    let cTokenContract;
    let wbtcWhale;

    before(async function () {
        await network.provider.request({
            method: "hardhat_impersonateAccount",
            params: [WBTC_WHALE],
        });

        // Set mainnet balance mock for test
        await network.provider.send("hardhat_setBalance", [
            WBTC_WHALE,
            "0x3635C9ADC5DEA00000",
        ]);

        wbtcWhale = await ethers.getSigner(WBTC_WHALE);

        const TestCompoundContract = await ethers.getContractFactory(
            "TestCompoundERC20",
            wbtcWhale,
        );

        testCompoundContract = await TestCompoundContract.deploy(WBTC, CWBTC);
    });

    it("Should", async () => {
        console.log("first");
    });
});
