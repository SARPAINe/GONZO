const fs = require("fs");
const { deployProxy } = require("@openzeppelin/truffle-upgrades");
const Main = artifacts.require("Main");
let scope1Address = fs.readFileSync("../.step1address").toString().trim();
module.exports = async function (deployer) {
    await deployProxy(Main, [scope1Address], {
        deployer,
        initializer: "initialize",
    });
};
