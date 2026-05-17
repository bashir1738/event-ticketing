// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IERC165 {
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}

interface IERC721Receiver {
    function onERC721Received(address operator, address from, uint256 tokenId, bytes calldata data) external returns (bytes4);
}

interface IERC721 is IERC165 {
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);

    function balanceOf(address owner) external view returns (uint256);
    function ownerOf(uint256 tokenId) external view returns (address);
    function approve(address to, uint256 tokenId) external;
    function getApproved(uint256 tokenId) external view returns (address);
    function setApprovalForAll(address operator, bool approved) external;
    function isApprovedForAll(address owner, address operator) external view returns (bool);
    function transferFrom(address from, address to, uint256 tokenId) external;
    function safeTransferFrom(address from, address to, uint256 tokenId) external;
    function safeTransferFrom(address from, address to, uint256 tokenId, bytes calldata data) external;
}

contract EventTicketNFT is IERC721 {
    string public name;
    string public symbol;
    address public organizer;
    uint256 public maxSupply;
    uint256 public mintPrice;
    uint256 public totalSupply;
    bool public eventActive = true;

    mapping(uint256 => address) private owners;
    mapping(address => uint256) private balances;
    mapping(uint256 => string) private tokenURIs;
    mapping(uint256 => address) private tokenApprovals;
    mapping(address => mapping(address => bool)) private operatorApprovals;

    event TicketMinted(address indexed buyer, uint256 indexed tokenId);

    modifier onlyOrganizer() {
        require(msg.sender == organizer, "Not organizer");
        _;
    }
    modifier onlyExistingToken(uint256 tokenId) {
        require(owners[tokenId] != address(0), "Token does not exist");
        _;
    }

    constructor(string memory _name, string memory _symbol, address _organizer, uint256 _maxSupply, uint256 _mintPrice) {
        name = _name;
        symbol = _symbol;
        organizer = _organizer;
        maxSupply = _maxSupply;
        mintPrice = _mintPrice;
    }

    function supportsInterface(bytes4 interfaceId) external pure override returns (bool) {
        return interfaceId == type(IERC165).interfaceId || interfaceId == type(IERC721).interfaceId;
    }

    function balanceOf(address owner) external view override returns (uint256) {
        require(owner != address(0), "Zero address");
        return balances[owner];
    }

    function ownerOf(uint256 tokenId)public view override onlyExistingToken(tokenId)returns (address){
        return owners[tokenId];
    }

    function mintTicket(string memory metadataURI) external payable {
        require(eventActive, "Event closed");
        require(msg.value >= mintPrice, "Insufficient payment");
        require(totalSupply < maxSupply, "Sold out");
        uint256 tokenId = ++totalSupply;
        owners[tokenId] = msg.sender;
        balances[msg.sender]++;
        tokenURIs[tokenId] = metadataURI;
        emit Transfer(address(0), msg.sender, tokenId);
        emit TicketMinted(msg.sender, tokenId);
    }

    function tokenURI(uint256 tokenId) external view onlyExistingToken(tokenId) returns (string memory){
        return tokenURIs[tokenId];
    }

    function approve(address to, uint256 tokenId) external override {
        address owner = ownerOf(tokenId);
        require(msg.sender == owner || operatorApprovals[owner][msg.sender], "Not owner or operator");
        tokenApprovals[tokenId] = to;
        emit Approval(owner, to, tokenId);
    }

    function getApproved(uint256 tokenId) external view override onlyExistingToken(tokenId) returns (address) {
        return tokenApprovals[tokenId];
    }
    
    function setApprovalForAll(address operator, bool approved) external override{
        operatorApprovals[msg.sender][operator] = approved;
        emit ApprovalForAll(msg.sender, operator, approved);
    }

    function isApprovedForAll(address owner, address operator) external view override returns (bool) {
        return operatorApprovals[owner][operator];
    }

    function transferFrom(address from, address to, uint256 tokenId) public override{
        require(ownerOf(tokenId) == from, "Wrong owner");
        require(to != address(0), "Invalid receiver");
        require(_isApprovedOrOwner(msg.sender, tokenId), "Not approved");
        _transfer(from, to, tokenId);
    }
    
    function safeTransferFrom(address from, address to, uint256 tokenId) external override{
        safeTransferFrom(from, to, tokenId, "");
    }

    function safeTransferFrom(address from, address to, uint256 tokenId, bytes memory data) public override {
        transferFrom(from, to, tokenId);
        require(_checkOnERC721Received(from, to, tokenId, data), "Receiver rejected NFT");
    }

    function _transfer(address from, address to, uint256 tokenId) internal {
        delete tokenApprovals[tokenId];
        balances[from]--;
        balances[to]++;
        owners[tokenId] = to;
        emit Transfer(from, to, tokenId);
    }

    function _isApprovedOrOwner(address spender, uint256 tokenId) internal view returns (bool) {
        address owner = ownerOf(tokenId);
        return (spender == owner || tokenApprovals[tokenId] == spender || operatorApprovals[owner][spender]);
    }

    function _checkOnERC721Received(address from, address to, uint256 tokenId, bytes memory data) internal returns (bool) {
        if (to.code.length == 0) return true;
        try IERC721Receiver(to).onERC721Received(msg.sender, from, tokenId, data) returns (bytes4 retval) {
            return retval == IERC721Receiver.onERC721Received.selector;
        } catch { return false; }
    }

    function withdraw()external onlyOrganizer {
        uint256 amount = address(this).balance;
        require( amount > 0, "No funds");
        (bool success, ) = payable(organizer).call{value: amount}("");
        require(success, "Transfer failed");
    }

    function closeEvent()external onlyOrganizer {
        eventActive = false;
    }
}