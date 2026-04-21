// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract TrustChainSepolia {
    address public admin;
    uint256 public totalJobs;
    uint256 public totalVerifiedRecruiters;
    
    mapping(address => bool) public isVerifiedRecruiter;
    mapping(address => string) public recruiterCompanyName;
    mapping(address => uint256) public recruiterStake;
    mapping(address => uint256) public recruiterReputation;
    mapping(string => JobPost) public jobs;
    mapping(string => bool) public cidExists;
    mapping(string => mapping(address => bool)) public userReported;
    
    uint256 public constant MIN_STAKE = 0.01 ether;
    uint256 public constant SLASH_PENALTY = 0.005 ether;
    uint256 public constant JOB_POST_FEE = 0.0005 ether;
    
    struct JobPost {
        address recruiter;
        string ipfsCID;
        bytes32 jobHash;
        uint256 timestamp;
        bool isActive;
        uint256 reportCount;
        string title;
        string companyName;
    }
    
    event RecruiterWhitelisted(address indexed recruiter, string companyName);
    event JobPosted(string indexed cid, address recruiter, string title, uint256 timestamp);
    event JobReported(string indexed cid, address reporter, uint256 reportCount);
    event StakeSlashed(address indexed recruiter, uint256 amount);
    
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }
    
    modifier onlyVerifiedRecruiter() {
        require(isVerifiedRecruiter[msg.sender], "Not verified");
        _;
    }
    
    constructor() {
        admin = msg.sender;
    }
    
    function whitelistRecruiter(address _recruiter, string memory _companyName) 
        external onlyAdmin 
    {
        require(!isVerifiedRecruiter[_recruiter], "Already whitelisted");
        isVerifiedRecruiter[_recruiter] = true;
        recruiterCompanyName[_recruiter] = _companyName;
        recruiterReputation[_recruiter] = 100;
        totalVerifiedRecruiters++;
        emit RecruiterWhitelisted(_recruiter, _companyName);
    }
    
    function stake() external payable onlyVerifiedRecruiter {
        require(msg.value >= MIN_STAKE, "Min stake 0.01 SepoliaETH");
        recruiterStake[msg.sender] += msg.value;
    }
    
    function postJob(
        string memory _ipfsCID,
        bytes32 _jobHash,
        string memory _title,
        string memory _companyName
    ) external payable onlyVerifiedRecruiter returns (bool) {
        require(recruiterStake[msg.sender] >= MIN_STAKE, "Must stake first");
        require(msg.value >= JOB_POST_FEE, "Job fee required");
        require(!cidExists[_ipfsCID], "CID already used");
        
        jobs[_ipfsCID] = JobPost({
            recruiter: msg.sender,
            ipfsCID: _ipfsCID,
            jobHash: _jobHash,
            timestamp: block.timestamp,
            isActive: true,
            reportCount: 0,
            title: _title,
            companyName: _companyName
        });
        
        cidExists[_ipfsCID] = true;
        totalJobs++;
        emit JobPosted(_ipfsCID, msg.sender, _title, block.timestamp);
        return true;
    }
    
    function verifyJob(string memory _ipfsCID, bytes32 _recomputedHash) 
        external view returns (
            bool isValid, 
            bool isActive, 
            address recruiter, 
            string memory companyName, 
            string memory title, 
            uint256 timestamp, 
            uint256 reputation
        ) 
    {
        require(cidExists[_ipfsCID], "Job not found");
        JobPost memory job = jobs[_ipfsCID];
        bool hashMatches = (job.jobHash == _recomputedHash);
        isValid = hashMatches && job.isActive && isVerifiedRecruiter[job.recruiter];
        return (isValid, job.isActive, job.recruiter, job.companyName, 
                job.title, job.timestamp, recruiterReputation[job.recruiter]);
    }
    
    function reportJob(string memory _ipfsCID) external {
        require(cidExists[_ipfsCID], "Job not found");
        require(!userReported[_ipfsCID][msg.sender], "Already reported");
        
        JobPost storage job = jobs[_ipfsCID];
        require(job.isActive, "Job inactive");
        
        job.reportCount++;
        userReported[_ipfsCID][msg.sender] = true;
        emit JobReported(_ipfsCID, msg.sender, job.reportCount);
        
        if (job.reportCount >= 5) {
            _slashRecruiter(job.recruiter);
            job.isActive = false;
        }
    }
    
    function _slashRecruiter(address _recruiter) internal {
        uint256 penalty = SLASH_PENALTY;
        if (recruiterStake[_recruiter] >= penalty) {
            recruiterStake[_recruiter] -= penalty;
            payable(admin).transfer(penalty);
            if (recruiterReputation[_recruiter] >= 10) {
                recruiterReputation[_recruiter] -= 10;
            }
            emit StakeSlashed(_recruiter, penalty);
        }
    }
    
    function withdrawStake() external onlyVerifiedRecruiter {
        uint256 amount = recruiterStake[msg.sender];
        require(amount > 0, "No stake");
        recruiterStake[msg.sender] = 0;
        payable(msg.sender).transfer(amount);
    }
    
    function getStats() external view returns (uint256, uint256, uint256, uint256) {
        return (totalJobs, totalVerifiedRecruiters, address(this).balance, MIN_STAKE);
    }
    
    receive() external payable {}
}