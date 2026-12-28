const { upgradeProxy } = require("@openzeppelin/truffle-upgrades");
const Main = artifacts.require("Main");
const existing_address = fs.readFileSync(".existingAddress").toString().trim();

module.exports = async function (deployer) {
    const instance = await upgradeProxy(existing_address, Main, { deployer });
    console.log("Upgraded", instance.address);
};
