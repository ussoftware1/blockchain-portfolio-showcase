const { expect } = require("chai");
const { ethers, network } = require("hardhat");

describe("PredictionMarketLite", function () {
  it("creates, resolves, and pays winning participants", async function () {
    const [owner, yesTrader, noTrader] = await ethers.getSigners();

    const Market = await ethers.getContractFactory("PredictionMarketLite");
    const market = await Market.deploy();

    const latest = await ethers.provider.getBlock("latest");
    const closeTime = latest.timestamp + 3600;

    await market.createMarket(ethers.id("Will BTC close above target?"), closeTime);

    await market.connect(yesTrader).buy(0, 0, { value: ethers.parseEther("1") });
    await market.connect(noTrader).buy(0, 1, { value: ethers.parseEther("1") });

    await network.provider.send("evm_setNextBlockTimestamp", [closeTime + 1]);
    await network.provider.send("evm_mine");

    await expect(market.resolve(0, 0))
      .to.emit(market, "MarketResolved")
      .withArgs(0, 0);

    await expect(market.connect(yesTrader).claim(0))
      .to.changeEtherBalance(yesTrader, ethers.parseEther("2"));

    await expect(market.connect(noTrader).claim(0))
      .to.be.revertedWith("No winning stake");
  });
});
