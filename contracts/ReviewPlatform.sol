// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ZamaEthereumConfig} from "@fhevm/solidity/config/ZamaConfig.sol";
import {FHE} from "@fhevm/solidity/lib/FHE.sol";
import {euint32} from "@fhevm/solidity/lib/FHE.sol";

// review platform with encrypted ratings
contract ReviewPlatform is ZamaEthereumConfig {
    using FHE for euint32;
    
    struct Review {
        address reviewer;
        address target;       // business/product being reviewed
        euint32 rating;       // 1-5 stars, encrypted
        euint32 content;      // encrypted review text
        uint256 timestamp;
    }
    
    mapping(uint256 => Review) public reviews;
    mapping(address => uint256[]) public targetReviews;
    mapping(address => euint32) public averageRatings;  // encrypted average
    uint256 public reviewCounter;
    
    event ReviewCreated(uint256 indexed reviewId, address reviewer, address target);
    
    function createReview(
        address target,
        euint32 encryptedRating,
        euint32 encryptedContent
    ) external returns (uint256 reviewId) {
        reviewId = reviewCounter++;
        reviews[reviewId] = Review({
            reviewer: msg.sender,
            target: target,
            rating: encryptedRating,
            content: encryptedContent,
            timestamp: block.timestamp
        });
        
        targetReviews[target].push(reviewId);
        
        // update average (simplified - would need proper aggregation)
        // averageRatings[target] = calculateNewAverage(target, encryptedRating);
        
        emit ReviewCreated(reviewId, msg.sender, target);
    }
    
    function getReviewCount(address target) external view returns (uint256) {
        return targetReviews[target].length;
    }
}

