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

  DiamondCutFacet deployed at: 0x3352cdf51a34737f9a752c9De4154FB1F2c4cF86
  DiamondLoupeFacet deployed at: 0xB943fcA29D1Ec540f20D0FdBb784287C778eC428B0
  ERC20Facet deployed at: 0xc76CB44c94C76B8866264f0262a4feA8AEdAd192
  Diamond deployed at: 0x7DC8E1c12990D90940de476f333CD5bb40bCE9
  Deployer address: 0x8Bef3cBF0F8C1f597CE441C7eE9De72DD0A4145b
```

### Network Information

- **Chain ID**: `4202`
- **Estimated gas price**: `0.000000507 gwei`
- **Estimated gas used**: `9762569`
- **Estimated cost**: `0.000000004949622483 ETH`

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

