const Payments = artifacts.require("Payments");

module.exports = async function (deployer, network, accounts) {
  await deployer.deploy(Payments);
  const contract = await Payments.deployed();

  // Simple demo role assignment:
  // accounts[0] admin (deployer)
  // accounts[1] sender
  // accounts[2] receiver
  // accounts[3] authorizer
  // accounts[4], accounts[5] banks
  await contract.setSender(accounts[1], true);
  await contract.setReceiver(accounts[2], true);
  await contract.setAuthorizer(accounts[3], true);
  await contract.setBank(accounts[4], true);
  await contract.setBank(accounts[5], true);

  console.log("Payments deployed at:", contract.address);
};