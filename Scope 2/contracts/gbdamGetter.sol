// SPDX-License-Identifier: MIT
pragma solidity 0.8.2;
import "./gbdamStorage.sol";
import "./interface.sol";

contract GetterGBDAMPDACMS is StorageGBDAMPDACMS {
    function getMasterToken(uint64 masterTokenID)
        external
        view
        returns (
            uint64,
            address,
            uint256,
            bool
        )
    {
        return (
            masterTokens[masterTokenID].assetRightTokenID,
            masterTokens[masterTokenID].masterTokenOwner,
            masterTokens[masterTokenID].initialRegistrationDate,
            masterTokens[masterTokenID].removeFlag
        );
    }

    function getCurrentOwnerOfMasterToken(uint64 masterTokenID)
        external
        view
        returns (address)
    {
        return masterTokens[masterTokenID].masterTokenOwner;
    }

    function getPreviousMasterTokenOwners(uint64 masterTokenID)
        external
        view
        returns (address[] memory)
    {
        return masterTokens[masterTokenID].prevMasterTokenOwners;
    }

    function getAssetRightTokenIDOfMasterToken(uint64 masterTokenID)
        external
        view
        returns (uint64)
    {
        return masterTokens[masterTokenID].assetRightTokenID;
    }

    function getInitialRegistrationDateOfMasterToken(uint64 masterTokenID)
        external
        view
        returns (uint256)
    {
        return masterTokens[masterTokenID].initialRegistrationDate;
    }

    function getIsMasterTokenRemoved(uint64 masterTokenID)
        external
        view
        returns (bool)
    {
        return masterTokens[masterTokenID].removeFlag;
    }

    function getBatchCounterOfMasterToken(uint64 masterTokenID)
        external
        view
        returns (uint256)
    {
        return masterTokens[masterTokenID].batchCounter;
    }

    function getBatchIDsOfMasterToken(uint256 masterTokenID)
        external
        view
        returns (string[] memory)
    {
        uint256 size = masterTokens[masterTokenID].batchIDs.length;
        uint256 counter = 0;
        for (uint256 i = 0; i < size; i++) {
            if (
                !salesTokenBatch[masterTokens[masterTokenID].batchIDs[i]]
                    .removeFlag
            ) {
                counter++;
            }
        }
        string[] memory batchIDs = new string[](counter);
        uint256 iterator = 0;
        for (uint256 i = 0; i < size; i++) {
            if (
                !salesTokenBatch[masterTokens[masterTokenID].batchIDs[i]]
                    .removeFlag
            ) {
                batchIDs[iterator] = masterTokens[masterTokenID].batchIDs[i];
                iterator++;
            }
        }
        return batchIDs;
    }

    function getLatestSalesInfoOfSalesToken(uint256 salesTokenID)
        external
        view
        returns (
            uint256, //masterTokenID
            address, // owner
            string memory, // price
            SalesMethod,
            uint256 //registration date
        )
    {
        string memory batchID = getBatchIDOfSalesToken(salesTokenID);
        return (
            getMasterTokenIDOfSalesToken(salesTokenID),
            getOwnerOfSalesToken(salesTokenID),
            salesTokenBatch[batchID].plannedSalesTokenPrice,
            salesTokenBatch[batchID].salesMethod,
            salesTokenBatch[batchID].initialRegistrationDate
        );
    }

    function getSalesInfo(string calldata _batchID)
        external
        view
        returns (
            uint256, //masterTokenID
            address, // owner
            string memory, // price
            SalesMethod,
            uint256 //registration date
        )
    {
        return (
            salesTokenBatch[_batchID].masterTokenID,
            salesTokenBatch[_batchID].ownerOfSalesTokenBatch,
            salesTokenBatch[_batchID].plannedSalesTokenPrice,
            salesTokenBatch[_batchID].salesMethod,
            salesTokenBatch[_batchID].initialRegistrationDate
        );
    }

    function getAssetRightTokenIDOfSalesTokenBatch(string calldata batchID)
        external
        view
        returns (uint64)
    {
        return
            masterTokens[salesTokenBatch[batchID].masterTokenID]
                .assetRightTokenID;
    }

    function getMasterTokenIDOfSalesTokenBatch(string calldata batchID)
        external
        view
        returns (uint256)
    {
        return salesTokenBatch[batchID].masterTokenID;
    }

    function getOwnerOfSalesTokenBatch(string calldata batchID)
        external
        view
        returns (address)
    {
        return salesTokenBatch[batchID].ownerOfSalesTokenBatch;
    }

    function getPlannedSalesTokenPriceOfSalesTokenBatch(string calldata batchID)
        external
        view
        returns (string memory)
    {
        return salesTokenBatch[batchID].plannedSalesTokenPrice;
    }

    function getTotalSalesTokenToMintOfSalesTokenBatch(string calldata batchID)
        external
        view
        returns (uint256)
    {
        return salesTokenBatch[batchID].totalSalesTokenToMint;
    }

    function getTotalSalesTokenInStocksOfSalesTokenBatch(
        string calldata batchID
    ) external view returns (uint256) {
        return salesTokenBatch[batchID].totalSalesTokenInStocks;
    }

    function getCertificate(uint256 salesTokenID)
        external
        view
        returns (
            address, //previous owner
            string memory //revenue share
        )
    {
        return (
            getPreviousOwnerOfSalesToken(salesTokenID),
            masterTokens[
                salesTokenBatch[salesTokens[salesTokenID].batchIDs[0]]
                    .masterTokenID
            ].revenueShare
        );
    }

    // has internal call
    function getPreviousOwnerOfSalesToken(uint256 salesTokenID)
        public
        view
        returns (address)
    {
        if (
            salesTokens[salesTokenID]
                .purchaseInformation
                .prevSalesTokenOwners
                .length == 0
        ) return address(0);
        else if (
            salesTokens[salesTokenID]
                .purchaseInformation
                .prevSalesTokenOwners
                .length == 1
        ) {
            return
                salesTokenBatch[salesTokens[salesTokenID].batchIDs[0]]
                    .ownerOfSalesTokenBatch;
        } else {
            uint256 size = salesTokens[salesTokenID]
                .purchaseInformation
                .prevSalesTokenOwners
                .length;
            return
                salesTokens[salesTokenID]
                    .purchaseInformation
                    .prevSalesTokenOwners[size - 2];
        }
    }

    // can be removed
    function getSalesToken(uint256 salesTokenID)
        external
        view
        returns (
            string memory, //batchID
            uint256, //masterTokenID
            uint64, // assetRightTokenID
            address, //owner of sales token
            uint256 // initial registration date
        )
    {
        return (
            getBatchIDOfSalesToken(salesTokenID),
            getMasterTokenIDOfSalesToken(salesTokenID),
            getAssetRightTokenIDOfSalesToken(salesTokenID),
            getOwnerOfSalesToken(salesTokenID),
            getSalesTokenInitialRegistrationDate(salesTokenID)
        );
    }

    function getSalesTokenIsSecondarySale(uint256 salesTokenID)
        external
        view
        returns (bool)
    {
        if (salesTokens[salesTokenID].batchIDs.length > 1) return true;
        else return false;
    }

    function getSalesTokenIsStoppedSelling(uint256 salesTokenID)
        external
        view
        returns (bool)
    {
        return salesTokens[salesTokenID].isStoppedSelling;
    }

    function getSalesTokenInitialRegistrationDate(uint256 salesTokenID)
        public
        view
        returns (uint256)
    {
        return
            salesTokenBatch[salesTokens[salesTokenID].batchIDs[0]]
                .initialRegistrationDate;
    }

    // has internal call
    function getBatchIDOfSalesToken(uint256 salesTokenID)
        public
        view
        returns (string memory)
    {
        uint256 index = salesTokens[salesTokenID].batchIDs.length;
        return salesTokens[salesTokenID].batchIDs[index - 1];
    }

    function getBatchIDsOfSalesToken(uint256 salesTokenID)
        external
        view
        returns (string[] memory)
    {
        return salesTokens[salesTokenID].batchIDs;
    }

    // has internal call
    function getMasterTokenIDOfSalesToken(uint256 salesTokenID)
        public
        view
        returns (uint256)
    {
        string memory batchID = getBatchIDOfSalesToken(salesTokenID);
        return salesTokenBatch[batchID].masterTokenID;
    }

    function getAssetRightTokenIDOfSalesToken(uint256 salesTokenID)
        public
        view
        returns (uint64)
    {
        uint256 masterTokenID = getMasterTokenIDOfSalesToken(salesTokenID);
        return masterTokens[masterTokenID].assetRightTokenID;
    }

    // has internal call
    function getOwnerOfSalesToken(uint256 salesTokenID)
        public
        view
        returns (address)
    {
        return salesTokens[salesTokenID].salesTokenOwner;
    }

    function getIsSecondarySale(uint256 salesTokenID)
        external
        view
        returns (bool)
    {
        return
            salesTokens[salesTokenID]
                .purchaseInformation
                .prevSalesTokenOwners
                .length > 1;
    }

    function getSalesTokensOfBatch(string calldata batchID)
        external
        view
        returns (uint256[] memory)
    {
        return salesTokenBatch[batchID].childSalesTokens;
    }

    function getPreviousSalesTokenOwners(uint256 salesTokenID)
        external
        view
        returns (address[] memory)
    {
        return
            salesTokens[salesTokenID].purchaseInformation.prevSalesTokenOwners;
    }

    function getSalesTokenAdmin(uint256 salesTokenID)
        external
        view
        returns (address)
    {
        return salesTokenAdmins[salesTokenID];
    }

    function getPurchaseInformation(uint256 salesTokenID)
        external
        view
        returns (
            address,
            uint256,
            string memory
        )
    {
        uint256 size = salesTokens[salesTokenID]
            .purchaseInformation
            .prevSalesTokenOwners
            .length;
        require(size > 0, "This token has not been purchased yet!!");
        return (
            salesTokens[salesTokenID].purchaseInformation.prevSalesTokenOwners[
                size - 1
            ],
            salesTokens[salesTokenID].purchaseInformation.obtainingDate[
                size - 1
            ],
            salesTokens[salesTokenID].purchaseInformation.prevSellingPrice[
                size - 1
            ]
        );
    }

    function getScope1Address() external view returns (address) {
        return scope1Address;
    }

    function getIsSalesTokenAvailableForSale(uint256 salesTokenID)
        external
        returns (bool)
    {
        return isSalesTokenAvailableForSale[salesTokenID];
    }
}
