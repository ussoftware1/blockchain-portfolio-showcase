const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("MilestoneEscrow", function () {
  it("funds, approves, and releases a milestone", async function () {
    const [client, contractor] = await ethers.getSigners();

    const amount1 = ethers.parseEther("1");
    const amount2 = ethers.parseEther("0.5");
    const descriptions = [
      ethers.id("Initial smart contract delivery"),
      ethers.id("Final review and deployment")
    ];

    const Escrow = await ethers.getContractFactory("MilestoneEscrow");
    const escrow = await Escrow.connect(client).deploy(
      contractor.address,
      [amount1, amount2],
      descriptions,
      { value: amount1 + amount2 }
    );

    await expect(escrow.connect(client).approveMilestone(0))
      .to.emit(escrow, "MilestoneApproved")
      .withArgs(0, amount1);

    await expect(escrow.connect(client).releaseMilestone(0))
      .to.changeEtherBalances([escrow, contractor], [-amount1, amount1]);

    const milestone = await escrow.getMilestone(0);
    expect(milestone.released).to.equal(true);
  });

  it("rejects release before approval", async function () {
    const [client, contractor] = await ethers.getSigners();
    const amount = ethers.parseEther("1");

    const Escrow = await ethers.getContractFactory("MilestoneEscrow");
    const escrow = await Escrow.connect(client).deploy(
      contractor.address,
      [amount],
      [ethers.id("Milestone")],
      { value: amount }
    );

    await expect(escrow.connect(client).releaseMilestone(0))
      .to.be.revertedWith("Not approved");
  });
});
