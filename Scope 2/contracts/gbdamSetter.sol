// SPDX-License-Identifier: MIT
pragma solidity 0.8.2;
import "@openzeppelin/contracts-upgradeable/token/ERC1155/ERC1155Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import "./gbdamStorage.sol";
import "./interface.sol";
import "@openzeppelin/contracts-upgradeable/security/PausableUpgradeable.sol";

contract SetterGBDAMPDACMS is
    Initializable,
    ERC1155Upgradeable,
    OwnableUpgradeable,
    PausableUpgradeable,
    StorageGBDAMPDACMS
{
    function setScope1Address(address _scope1Address) external onlyOwner {
        require(
            _scope1Address != address(0),
            "Scope 1 address is a zero address"
        );
        scope1Address = _scope1Address;
    }

    function productInfoReg(
        ProductInfoReg calldata _productInfoReg,
        uint256[] calldata tokenIDs,
        address[] calldata _salesTokenAdmins
    ) external whenNotPaused {
        _initializeMasterToken(
            tokenIDs[tokenIDs.length - 1], // master Token ID
            _productInfoReg.assetRightTokenID, // asset token ID
            _productInfoReg.ownerOfTokens, // masterTokenOwner
            _productInfoReg.revenueShare,
            _productInfoReg.masterTokenURI
        );
        _initializeSalesTokenBatch(
            _productInfoReg.salesBatchID, // batch ID
            tokenIDs[tokenIDs.length - 1], // master token ID
            _productInfoReg.plannedSalesPrice, // planned sales price
            tokenIDs.length - 1, // totalSalesTokenToMint
            _productInfoReg.salesMethod
        );
        _initializeSalesTokens(
            _productInfoReg.salesBatchID, // batch ID
            tokenIDs, // array of sales token IDs
            _salesTokenAdmins, // admins of each sales tokens
            tokenIDs.length - 1
        );
        _mintTokens(
            _productInfoReg.ownerOfTokens,
            tokenIDs,
            1,
            "Master and sales tokens generated."
        );
    }

    function productInfoRefReg(
        ProductInfoRefReg calldata _productInfoRefReg,
        uint256[] calldata salesTokenIDs,
        address[] calldata _salesTokenAdmins
    )
        external
        whenNotPaused
        isOwnerOfMasterToken(_productInfoRefReg.masterTokenID)
    {
        _initializeSalesTokenBatch(
            _productInfoRefReg.salesBatchID, // batch ID
            _productInfoRefReg.masterTokenID, // master token ID
            _productInfoRefReg.plannedSalesPrice, // planned sales price
            salesTokenIDs.length, // totalSalesTokenToMint
            _productInfoRefReg.salesMethod
        );
        _initializeSalesTokens(
            _productInfoRefReg.salesBatchID, // batch ID
            salesTokenIDs, // array of sales token IDs
            _salesTokenAdmins, // admins of each sales tokens
            salesTokenIDs.length
        );
        _mintTokens(
            _productInfoRefReg.ownerOfTokens,
            salesTokenIDs,
            2,
            "Sales tokens generated."
        );
    }

    // need to check for sales token generation.
    function removeBatch(string calldata batchID)
        external
        isOwnerOfMasterToken(salesTokenBatch[batchID].masterTokenID) //batch owner
        masterTokenNotRemoved(salesTokenBatch[batchID].masterTokenID)
        masterTokenAlreadyRegistered(salesTokenBatch[batchID].masterTokenID)
        whenNotPaused
    {
        require(
            !salesTokenBatch[batchID].removeFlag,
            "The Sales Token Batch has already been removed."
        );
        salesTokenBatch[batchID].removeFlag = true;
        masterTokens[salesTokenBatch[batchID].masterTokenID].batchCounter--;
        emit BatchRemoved(
            salesTokenBatch[batchID].masterTokenID,
            batchID,
            "Batch Removed."
        );
        if (
            masterTokens[salesTokenBatch[batchID].masterTokenID].batchCounter ==
            0
        ) {
            _removeMasterToken(salesTokenBatch[batchID].masterTokenID);
        }
    }

    function initialPurchase(
        uint256 salesTokenID,
        address buyer,
        string calldata unitPrice
    )
        external
        isSalesTokenRegistered(salesTokenID)
        isSalesTokenBatchRemoved(salesTokens[salesTokenID].batchIDs[0])
        whenNotPaused
    {
        uint256 inStock = salesTokenBatch[salesTokens[salesTokenID].batchIDs[0]]
            .totalSalesTokenInStocks;
        require(inStock >= 1, "Not enough sales tokens in stock!");

        salesTokenBatch[salesTokens[salesTokenID].batchIDs[0]]
            .totalSalesTokenInStocks--;

        address currentOwner = salesTokens[salesTokenID].salesTokenOwner;
        salesTokens[salesTokenID].salesTokenOwner = buyer;

        salesTokens[salesTokenID].purchaseInformation.prevSalesTokenOwners.push(
                buyer
            );
        salesTokens[salesTokenID].purchaseInformation.obtainingDate.push(
            block.timestamp
        );
        salesTokens[salesTokenID].purchaseInformation.prevSellingPrice.push(
            unitPrice
        );

        emit TransactedSalesToken(
            currentOwner,
            buyer,
            salesTokenID,
            "Sales Token Transferred."
        );

        safeTransferFrom(currentOwner, buyer, salesTokenID, 1, "");
    }

    function changePriceOfSalesToken(
        uint256 salesTokenID,
        string calldata newSalesTokenSellingPrice
    )
        external
        isSalesTokenOwner(salesTokenID)
        isSecondarySale(salesTokenID)
        whenNotPaused
    {
        uint256 index = salesTokens[salesTokenID].batchIDs.length;
        string memory batchID = salesTokens[salesTokenID].batchIDs[index - 1];
        require(
            msg.sender == salesTokenBatch[batchID].ownerOfSalesTokenBatch,
            "You have not put this item for sale yet!!"
        );
        require(
            !salesTokenBatch[batchID].removeFlag,
            "The sales token Batch is removed."
        );
        salesTokenBatch[batchID]
            .plannedSalesTokenPrice = newSalesTokenSellingPrice;
    }

    function salesInfoReg(
        uint256 salesTokenID,
        string calldata _batchID,
        SalesMethod _salesMethod,
        string calldata _plannedSalesPrice
    ) external isSalesTokenOwner(salesTokenID) whenNotPaused {
        uint256 masterTokenID = salesTokenBatch[
            salesTokens[salesTokenID].batchIDs[0]
        ].masterTokenID;
        require(
            salesTokens[salesTokenID]
                .purchaseInformation
                .prevSalesTokenOwners
                .length > 0,
            "Initial sale is not done yet!!"
        );

        uint256 ownerCount = salesTokens[salesTokenID]
            .purchaseInformation
            .prevSalesTokenOwners
            .length;
        uint256 batchCount = salesTokens[salesTokenID].batchIDs.length;
        require(
            ownerCount == batchCount,
            "The item is already in the market for sale!!"
        );
        salesTokens[salesTokenID].batchIDs.push(_batchID);
        salesTokens[salesTokenID].isStoppedSelling = false; // selling is started again
        salesTokenBatch[_batchID].masterTokenID = masterTokenID;
        address salesTokenBatchOwner = salesTokens[salesTokenID]
            .salesTokenOwner;
        salesTokenBatch[_batchID].ownerOfSalesTokenBatch = salesTokenBatchOwner; //batch owner is current token owner for sales info?
        salesTokenBatch[_batchID].plannedSalesTokenPrice = _plannedSalesPrice;
        salesTokenBatch[_batchID].childSalesTokens.push(salesTokenID);
        salesTokenBatch[_batchID].batchRegistered = true;
        salesTokenBatch[_batchID].salesMethod = _salesMethod;
        salesTokenBatch[_batchID].initialRegistrationDate = block.timestamp;
        isSalesTokenAvailableForSale[salesTokenID] = true;
        emit SalesTokenBatchInitialized(
            _batchID,
            masterTokens[masterTokenID].assetRightTokenID,
            masterTokenID,
            salesTokenBatchOwner,
            2,
            "Sales Information Registered."
        );
        emit EmitSalesTokenID(salesTokenID);
    }

    function secondaryPurchase(
        uint256 salesTokenID,
        address buyer,
        string calldata unitPrice
    )
        external
        isSecondarySale(salesTokenID)
        saleEnabled(salesTokenID)
        whenNotPaused
    {
        address currentOwner = salesTokens[salesTokenID].salesTokenOwner;
        salesTokens[salesTokenID].salesTokenOwner = buyer;
        salesTokens[salesTokenID].purchaseInformation.prevSalesTokenOwners.push(
                buyer
            );
        salesTokens[salesTokenID].purchaseInformation.obtainingDate.push(
            block.timestamp
        );
        salesTokens[salesTokenID].purchaseInformation.prevSellingPrice.push(
            unitPrice
        );
        emit TransactedSalesToken(
            currentOwner,
            buyer,
            salesTokenID,
            "Sales Token Transferred."
        );
        safeTransferFrom(currentOwner, buyer, salesTokenID, 1, "");
    }

    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) public override whenNotPaused {
        require(
            isSalesTokenAvailableForSale[id] ||
                salesTokens[id]
                    .purchaseInformation
                    .prevSalesTokenOwners
                    .length ==
                1,
            "You don't have permission to sell this token!!!"
        );
        require(msg.sender == salesTokenAdmins[id], "You are not the admin!");
        isSalesTokenAvailableForSale[id] = false;
        _safeTransferFrom(from, to, id, amount, data);
    }

    function stopSale(uint256 salesTokenID)
        external
        isSalesTokenOwner(salesTokenID)
        isSecondarySale(salesTokenID)
    {
        require(
            !salesTokens[salesTokenID].isStoppedSelling,
            "Sales token is already removed!"
        ); // without this stopSale can be called multiple times and
        // in the process removing all the batchIDs
        uint256 index = salesTokens[salesTokenID].batchIDs.length;
        string memory batchID = salesTokens[salesTokenID].batchIDs[index - 1];
        require(
            msg.sender == salesTokenBatch[batchID].ownerOfSalesTokenBatch,
            "You have not put this item for sale yet!!"
        );
        isSalesTokenAvailableForSale[salesTokenID] = false;
        salesTokens[salesTokenID].isStoppedSelling = true;
        salesTokens[salesTokenID].batchIDs.pop();

        emit SalesStopped(salesTokenID, "Sales Token Stopped or Removed");
    }

    function _initializeMasterToken(
        uint256 masterTokenID,
        uint64 assetRightTokenID,
        address masterTokenOwner,
        string calldata revenueShare,
        string calldata masterTokenURI
    ) private isMasterTokenIDAvailable(masterTokenID) {
        require(
            _getIsAssetRightTokenRegistered(assetRightTokenID),
            "Asset Token is not registered!"
        );
        masterTokens[masterTokenID].assetRightTokenID = assetRightTokenID;
        masterTokens[masterTokenID].masterTokenOwner = masterTokenOwner;
        masterTokens[masterTokenID].prevMasterTokenOwners.push(
            masterTokenOwner
        );
        masterTokens[masterTokenID].revenueShare = revenueShare;
        masterTokens[masterTokenID].initialRegistrationDate = block.timestamp;
        masterTokens[masterTokenID].URIOfMasterToken = masterTokenURI;
        isMasterTokenRegistered[masterTokenID] = true;
        emit MasterTokenInitialized(
            assetRightTokenID,
            masterTokenID,
            masterTokenOwner,
            "Master Token Initialized."
        );
    }

    // mapping(uint64 => mapping(uint8 => SalesTokenBatch)) public salesTokenBatch;
    function _initializeSalesTokenBatch(
        string calldata batchID,
        uint256 masterTokenID,
        // address ownerOfSalesTokenBatch,
        string calldata planedSalesTokenPrice,
        uint256 totalSalesTokenToMint, // how many sales tokens will be generated for this batch
        SalesMethod salesMethod
    )
        private
        masterTokenNotRemoved(masterTokenID)
        masterTokenAlreadyRegistered(masterTokenID)
        isSalesTokenBatchAvailable(batchID)
    {
        salesTokenBatch[batchID].masterTokenID = masterTokenID;
        salesTokenBatch[batchID].ownerOfSalesTokenBatch = masterTokens[
            masterTokenID
        ].masterTokenOwner;

        salesTokenBatch[batchID].plannedSalesTokenPrice = planedSalesTokenPrice;
        salesTokenBatch[batchID].salesMethod = salesMethod;
        salesTokenBatch[batchID].totalSalesTokenToMint = totalSalesTokenToMint;
        salesTokenBatch[batchID]
            .totalSalesTokenInStocks = totalSalesTokenToMint;
        salesTokenBatch[batchID].initialRegistrationDate = block.timestamp;
        // increment in master token
        masterTokens[masterTokenID].batchCounter += 1;
        masterTokens[masterTokenID]
            .totalNumberOfSalesTokens += totalSalesTokenToMint;
        masterTokens[masterTokenID].batchIDs.push(batchID);
        isSalesTokenBatchRegistered[batchID] = true;
        emit SalesTokenBatchInitialized(
            batchID,
            masterTokens[masterTokenID].assetRightTokenID,
            masterTokenID,
            salesTokenBatch[batchID].ownerOfSalesTokenBatch,
            1,
            "Sales Token Batch Initialized."
        );
    }

    //need to push in childSalesTokens
    function _initializeSalesTokens(
        string calldata batchID,
        uint256[] calldata salesTokenIDs, // sales token IDs
        address[] calldata _salesTokenAdmins, // admin array for each sales token
        // address ownerOfTokens,
        uint256 salesTokenLength
    ) private {
        require(
            !salesTokenBatch[batchID].batchRegistered, // until tokens are not genrated the batch is not registered
            "Sales token has already been generated for this batch!"
        );
        require(
            salesTokenLength == salesTokenBatch[batchID].totalSalesTokenToMint,
            "Number of Sales Token is not equal to allowed number of Mintable Tokens!"
        );
        require(
            salesTokenLength == _salesTokenAdmins.length,
            "Number of Sales Token is not equal to allowed number of admins!"
        );

        for (uint256 index = 0; index < salesTokenLength; index++) {
            require(
                (salesTokens[salesTokenIDs[index]].salesTokenOwner ==
                    address(0)),
                "A sales token is already registered under these IDs."
            );
            salesTokenBatch[batchID].childSalesTokens.push(
                salesTokenIDs[index]
            );
            salesTokens[salesTokenIDs[index]].batchIDs.push(batchID);
            salesTokens[salesTokenIDs[index]].salesTokenOwner = salesTokenBatch[
                batchID
            ].ownerOfSalesTokenBatch;
            salesTokenAdmins[salesTokenIDs[index]] = _salesTokenAdmins[index];
        }
        salesTokenBatch[batchID].batchRegistered = true;
    }

    function _mintTokens(
        address ownerOfTokens,
        uint256[] calldata tokenIDs,
        uint256 functionType,
        string memory data
    ) private {
        uint256 size = tokenIDs.length;
        uint256[] memory amounts = new uint256[](size);
        for (uint256 index = 0; index < size; index++) {
            amounts[index] = 1;
        }

        emit TokensGenerated(ownerOfTokens, tokenIDs, functionType, data);

        _mintBatch(ownerOfTokens, tokenIDs, amounts, "");
    }

    function _removeMasterToken(uint256 masterTokenID) private {
        masterTokens[masterTokenID].removeFlag = true;
        emit ProductInfoRemoved(masterTokenID, "Product Information Removed.");
    }
}
