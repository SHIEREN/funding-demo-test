
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Crowdfunding {
    struct Campaign {
        address creator;
        string title;
        string description;
        uint256 target;
        uint256 raised;
        uint256 deadline;
        bool completed;
    }
    
    Campaign[] public campaigns;
    mapping(uint256 => mapping(address => uint256)) public contributions;
    
    event CampaignCreated(uint256 indexed id, address indexed creator, string title, uint256 target, uint256 deadline);
    event ContributionMade(uint256 indexed campaignId, address indexed contributor, uint256 amount);
    event CampaignCompleted(uint256 indexed campaignId, uint256 totalRaised);
    
    function createCampaign(
        string memory _title,
        string memory _description,
        uint256 _target,
        uint256 _duration
    ) public returns (uint256) {
        require(_target > 0, "Target must be greater than 0");
        require(_duration > 0, "Duration must be greater than 0");
        
        uint256 deadline = block.timestamp + _duration;
        
        campaigns.push(Campaign({
            creator: msg.sender,
            title: _title,
            description: _description,
            target: _target,
            raised: 0,
            deadline: deadline,
            completed: false
        }));
        
        uint256 campaignId = campaigns.length - 1;
        emit CampaignCreated(campaignId, msg.sender, _title, _target, deadline);
        
        return campaignId;
    }
    
    function contribute(uint256 _id) public payable {
        require(_id < campaigns.length, "Campaign does not exist");
        Campaign storage campaign = campaigns[_id];
        
        require(block.timestamp < campaign.deadline, "Campaign has ended");
        require(!campaign.completed, "Campaign is already completed");
        require(msg.value > 0, "Contribution must be greater than 0");
        
        campaign.raised += msg.value;
        contributions[_id][msg.sender] += msg.value;
        
        emit ContributionMade(_id, msg.sender, msg.value);
        
        if (campaign.raised >= campaign.target) {
            campaign.completed = true;
            payable(campaign.creator).transfer(campaign.raised);
            emit CampaignCompleted(_id, campaign.raised);
        }
    }
    
    function getCampaign(uint256 _id) public view returns (Campaign memory) {
        require(_id < campaigns.length, "Campaign does not exist");
        return campaigns[_id];
    }
    
    function getCampaignCount() public view returns (uint256) {
        return campaigns.length;
    }
    
    function getContribution(uint256 _campaignId, address _contributor) public view returns (uint256) {
        return contributions[_campaignId][_contributor];
    }
}
