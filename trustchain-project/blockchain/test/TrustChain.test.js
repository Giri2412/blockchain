const { expect } = require("chai");

describe("TrustChainSepolia", function () {
  let trustChain, admin, recruiter, seeker;
  
  beforeEach(async function () {
    [admin, recruiter, seeker] = await ethers.getSigners();
    const TrustChain = await ethers.getContractFactory("TrustChainSepolia");
    trustChain = await TrustChain.deploy();
    await trustChain.waitForDeployment();
  });
  
  it("Should deploy with correct admin", async function () {
    expect(await trustChain.admin()).to.equal(admin.address);
  });
  
  it("Should whitelist a recruiter", async function () {
    await trustChain.whitelistRecruiter(recruiter.address, "Test Corp");
    expect(await trustChain.isVerifiedRecruiter(recruiter.address)).to.be.true;
    expect(await trustChain.recruiterCompanyName(recruiter.address)).to.equal("Test Corp");
  });
  
  it("Should allow staking", async function () {
    await trustChain.whitelistRecruiter(recruiter.address, "Test Corp");
    await trustChain.connect(recruiter).stake({ value: ethers.parseEther("0.01") });
    expect(await trustChain.recruiterStake(recruiter.address)).to.equal(ethers.parseEther("0.01"));
  });
  
  it("Should allow posting a job", async function () {
    await trustChain.whitelistRecruiter(recruiter.address, "Test Corp");
    await trustChain.connect(recruiter).stake({ value: ethers.parseEther("0.01") });
    
    const cid = "QmTest123";
    const hash = ethers.keccak256(ethers.toUtf8Bytes("test data"));
    
    await trustChain.connect(recruiter).postJob(cid, hash, "Software Engineer", "Test Corp", {
      value: ethers.parseEther("0.0005")
    });
    
    expect(await trustChain.totalJobs()).to.equal(1);
  });
  
  it("Should reject unverified recruiter", async function () {
    const cid = "QmTest123";
    const hash = ethers.keccak256(ethers.toUtf8Bytes("test data"));
    
    await expect(
      trustChain.connect(seeker).postJob(cid, hash, "Scam Job", "Fake Corp", {
        value: ethers.parseEther("0.0005")
      })
    ).to.be.revertedWith("Not verified");
  });
});