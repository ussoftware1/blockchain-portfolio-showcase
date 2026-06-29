const { ethers } = require("hardhat");

async function main() {
  const [deployer, contractor] = await ethers.getSigners();

  console.log("Deploying with:", deployer.address);

  const Token = await ethers.getContractFactory("DemoToken");
  const token = await Token.deploy();
  await token.waitForDeployment();

  const Vault = await ethers.getContractFactory("RewardTokenVault");
  const vault = await Vault.deploy(token.target);
  await vault.waitForDeployment();

  const Market = await ethers.getContractFactory("PredictionMarketLite");
  const market = await Market.deploy();
  await market.waitForDeployment();

  const Escrow = await ethers.getContractFactory("MilestoneEscrow");
  const amount = ethers.parseEther("0.1");
  const escrow = await Escrow.deploy(
    contractor.address,
    [amount],
    [ethers.id("Local demo milestone")],
    { value: amount }
  );
  await escrow.waitForDeployment();

  console.log("DemoToken:", token.target);
  console.log("RewardTokenVault:", vault.target);
  console.log("PredictionMarketLite:", market.target);
  console.log("MilestoneEscrow:", escrow.target);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
