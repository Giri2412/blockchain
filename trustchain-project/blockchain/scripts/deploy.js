const hre = require("hardhat");

async function main() {
  console.log("🚀 Deploying TrustChain to Sepolia Testnet...");
  
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying with account:", deployer.address);
  
  const balance = await deployer.provider.getBalance(deployer.address);
  console.log("Account balance:", hre.ethers.formatEther(balance), "SepoliaETH");
  
  const TrustChain = await hre.ethers.getContractFactory("TrustChainSepolia");
  const trustChain = await TrustChain.deploy();
  
  await trustChain.waitForDeployment();
  const address = await trustChain.getAddress();
  
  console.log("✅ TrustChain deployed to:", address);
  console.log("🔗 View on Etherscan: https://sepolia.etherscan.io/address/" + address);
  
  const fs = require("fs");
  const deploymentInfo = {
    contractAddress: address,
    network: "sepolia",
    chainId: 11155111,
    deployer: deployer.address,
    timestamp: new Date().toISOString()
  };
  
  fs.writeFileSync("deployment-info.json", JSON.stringify(deploymentInfo, null, 2));
  console.log("📁 Deployment info saved to deployment-info.json");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});