import hre from "hardhat";

async function main() {
  console.log("Deploying EventFactory...");

  const EventFactory = await hre.ethers.getContractFactory("EventFactory");
  const eventFactory = await EventFactory.deploy();

  await eventFactory.waitForDeployment();

  const address = await eventFactory.getAddress();
  console.log(`EventFactory deployed successfully to: ${address}`);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
