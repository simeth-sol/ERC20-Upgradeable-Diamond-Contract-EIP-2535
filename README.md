# ERC20 Diamond (EIP-2535) - Minimal Example Project

This project demonstrates an ERC20 token implemented using the **Diamond Standard (EIP-2535)**.

---

## Project Structure

```
contracts/
│── interfaces/
│   └── IERC20.sol            # ERC20 interface
│
│── libs/
│   └── LibDiamond.sol        # Diamond storage + helpers
│   └── LibERC20.sol          # ERC20 storage + helpers
│
│── facets/
│   └── DiamondCutFacet.sol   # Add facet functions (selectors)
│   └── DiamondLoupeFacet.sol # View facets/selectors
│   └── OwnershipFacet.sol    # Owner functions
│   └── ERC20Facet.sol        # ERC20 logic
│
└── Diamond.sol               # Core Diamond contract
```

---

## Deployment Logs

```
== Logs ==
  DiamondCutFacet deployed at: 0x85db9b319B383C96C1c25beb2793c842583fDf26
  DiamondLoupeFacet deployed at: 0x8750a41Bb4DBE270D01846a494871C6930440e11
  ERC20Facet deployed at: 0xf6924C87c54D10375DcD115EcD0101D1dF2173BC
  Diamond deployed at: 0xF65E0B6889bC5d8f8785623a2e43582774590BdE
  All facets initialized in diamond
  Diamond contract deployed at: 0xF65E0B6889bC5d8f8785623a2e43582774590BdE
  Deployer address: 0x8Bef3cBF0F8C1f597CE441C7eE9De72DD0A4145b
```

### Network Information

- **Chain ID**: `4202`
- **Estimated gas price**: `0.000000507 gwei`
- **Estimated gas used**: `9762569`
- **Estimated cost**: `0.000000004949622483 ETH`

### Deployment Success

- **DiamondCutFacet**  → [0x85db9b319B383C96C1c25beb2793c842583fDf26](https://sepolia-blockscout.lisk.com/address/0x85db9b319B383C96C1c25beb2793c842583fDf26)
- **DiamondLoupeFacet** → [0x8750a41Bb4DBE270D01846a494871C6930440e11](https://sepolia-blockscout.lisk.com/address/0x8750a41Bb4DBE270D01846a494871C6930440e11)
- **ERC20Facet** → [0xf6924C87c54D10375DcD115EcD0101D1dF2173BC](https://sepolia-blockscout.lisk.com/address/0xf6924C87c54D10375DcD115EcD0101D1dF2173BC)
- **Diamond** → [0xF65E0B6889bC5d8f8785623a2e43582774590BdE](https://sepolia-blockscout.lisk.com/address/0xF65E0B6889bC5d8f8785623a2e43582774590BdE)


---

## How to Use

1. Deploy the `Diamond` contract with your address as the owner.
2. Deploy the facets (`DiamondCutFacet`, `DiamondLoupeFacet`, `OwnershipFacet`, `ERC20Facet`).
3. Use `DiamondCutFacet.addFunctions` to register facet function selectors with the Diamond.
4. Initialize ERC20 parameters via `ERC20Facet.initERC20()`.
5. Interact with the ERC20 functions (`transfer`, `approve`, `mint`, etc.) through the **Diamond address**.

---

## References
- [EIP-2535: Diamond Standard](https://eips.ethereum.org/EIPS/eip-2535)
- Nick Mudge’s Diamond Reference Implementations

---

