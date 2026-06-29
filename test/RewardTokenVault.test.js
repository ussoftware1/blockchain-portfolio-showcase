const { expect } = require("chai");
const { ethers, network } = require("hardhat");

describe("RewardTokenVault", function () {
  it("locks and releases tokens after unlock time", async function () {
    const [owner, user] = await ethers.getSigners();

    const Token = await ethers.getContractFactory("DemoToken");
    const token = await Token.deploy();

    const Vault = await ethers.getContractFactory("RewardTokenVault");
    const vault = await Vault.deploy(token.target);

    const amount = ethers.parseEther("100");
    await token.mint(user.address, amount);
    await token.connect(user).approve(vault.target, amount);

    await expect(vault.connect(user).deposit(amount, 3600))
      .to.emit(vault, "Deposited");

    await expect(vault.connect(user).withdraw(0))
      .to.be.revertedWith("Still locked");

    const latest = await ethers.provider.getBlock("latest");
    await network.provider.send("evm_setNextBlockTimestamp", [latest.timestamp + 3601]);
    await network.provider.send("evm_mine");

    await expect(vault.connect(user).withdraw(0))
      .to.emit(vault, "Withdrawn");

    expect(await token.balanceOf(user.address)).to.equal(amount);
  });
});
