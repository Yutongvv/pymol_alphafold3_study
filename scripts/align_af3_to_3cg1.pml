reinitialize

# Load AlphaFold 3 model_0 from WSL. If this path fails in Windows PyMOL,
# use File > Open and select the same CIF file manually, then keep the object name as af3.
load //wsl.localhost/Ubuntu-24.04/home/yutongwang/project_2026/alphafold3/fold_2026_04_25_21_19/fold_2026_04_25_21_19_model_0.cif, af3

# Fetch the experimental crystal structure from the PDB.
fetch 3cg1, xtal, type=cif, async=0

# Keep only protein atoms for alignment.
remove solvent
remove af3 and not polymer.protein
remove xtal and not polymer.protein

# AF3 residues 1-21 have low pLDDT, and 1-25 correspond to the signal peptide/N-terminal segment.
# AF3 template mapping shows that AF3 residues 26-317 align to 3CG1 chain A residues 32-323.
select af3_core, af3 and chain A and resi 26-317 and name CA
select xtal_core, xtal and chain A and resi 32-323 and name CA

# Strict CA alignment over the predefined residue range, with no outlier rejection.
# Use the RMSD and atom count printed by this command for reporting.
align af3_core, xtal_core, cycles=0

# Display.
hide everything
show cartoon, af3 or xtal
color cyan, af3
color gray70, xtal
color orange, af3 and chain A and resi 1-25
show sticks, af3 and chain A and resi 1-25
set cartoon_transparency, 0.35, af3
zoom af3 or xtal

# Optional: show selected core residues used for RMSD.
show spheres, af3_core or xtal_core
set sphere_scale, 0.18, af3_core or xtal_core
