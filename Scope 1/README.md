# p1396_GDAMS_smart_contract_branch

This branch consists of all the smart contracts files,the necessary file to deploy those smart contracts and blockchain network related information.

## Table of Contents

- [p1396_GDAMS_smart_contract_branch](#p1396_gdams_smart_contract_branch)
  - [Table of Contents](#table-of-contents)
  - [Clone repository](#clone-repository)
  - [Checkout to smart contract branch](#checkout-to-smart-contract-branch)
  - [Installations](#installations)
    - [Node](#node)
    - [Truffle](#truffle)
      - [Requirements](#requirements)
    - [Dependencies](#dependencies)
  - [Compile smart contracts](#compile-smart-contracts)
  - [Deploy smart contracts](#deploy-smart-contracts)

## Clone repository

To clone the repository, open terminal and use the following command. User your own username instead of "user.name"
`git clone "https://user.name@review2.bjitgroup.com:8443/a/p1396_gonzo_digital_asset_management_system"`

## Checkout to smart contract branch

To work with smart contracts you need to checkout to base-smart-contract. To do so, use the following command
`git checkout origin/base-smart-contract`

## Installations

### Node

-   #### Node installation on Windows

    Just go on [official Node.js website](https://nodejs.org/) and download the installer.
    Also, be sure to have `git` available in your PATH, `npm` might need it (You can find git [here](https://git-scm.com/)).

-   #### Node installation on Ubuntu

    You can install nodejs and npm easily with apt install, just run the following commands.

        $ sudo apt install nodejs
        $ sudo apt install npm

-   #### Other Operating Systems
    You can find more information about the installation on the [official Node.js website](https://nodejs.org/) and the [official NPM website](https://npmjs.org/).

If the installation was successful, you should be able to run the following command.

    $ node --version
    v8.11.3

    $ npm --version
    6.1.0

If you need to update `npm`, you can make it using `npm`! Cool right? After running the following command, just open again the command line and be happy.

    $ npm install npm -g

### Truffle

#### Requirements

-   NodeJS v8.9.4 or later
-   Windows, Linux or Mac OS X

if you have npm installed you can simply open a terminal and run `npm install -g truffle` to install truffle globally

### Dependencies

To install all the dependencies included in the package.json file

    npm install

## Compile smart contracts

Before you start modifying smart contracts you need to have a mnemonic phrase which consists of 12-24 words to start working. It can generate an infinite number of private keys. You need to create **.secret** file and put your mnemonic phrase there.
Make necessary changes to your smart contract and use the following command to compile-
`truffle compile solidityFile.sol`
If you want to install all smart contracts then use the following command-
`truffle compile --all`

## Deploy smart contracts

To deploy smart contracts you need to have a migration file and network related information in the truffle-config.js file.
`truffle migrate -f 1 --to 1`
You can also include network option
`truffle migrate -f 1 --to 1 --network networkName`
