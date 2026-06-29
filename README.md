# FAHP_EXPRESS
FAHP-Express: Reduced-Comparison Fuzzy AHP Based on AHP-Express
Overview

This repository contains the MATLAB implementation of FAHP-Express, a reduced-comparison fuzzy weighting method based on AHP-Express and the Buckley Fuzzy Analytic Hierarchy Process (FAHP).

The proposed approach reconstructs the complete pairwise comparison matrix from only (n−1) judgments, converts the reconstructed comparisons into trapezoidal fuzzy numbers through linguistic-scale interpolation, and computes fuzzy weights using the original Buckley geometric mean formulation.

The implementation also provides a comprehensive comparison between the proposed approach and the conventional Buckley FAHP.

Features
Conventional Buckley FAHP
Proposed FAHP-Express weighting procedure
Automatic reconstruction of the pairwise comparison matrix
Trapezoidal fuzzy interpolation (MOU scale)
Individual and group fuzzy weight computation
Statistical comparison between both methods
Fuzzy uncertainty preservation analysis
Automatic generation of tables and figures
Export of all results to Excel

Unlike previous approaches, only the elicitation stage is modified. Once the complete fuzzy comparison matrix is reconstructed, the conventional Buckley FAHP weighting procedure remains unchanged
%%
Input Data

The input workbook contains one worksheet per expert.
Each worksheet stores:
- Pairwise comparison matrix (Buckley)
- AHP-Express reference comparisons
- Criteria evaluations

The example dataset contains:
18 stakeholders
5 evaluation criteria

Outputs

The script automatically generates:

Group comparison
Criteria weights
Ranking comparison
Weight differences
Individual comparison
MAE
RMSE
Euclidean distance
Criterion-level statistics
Fuzzy analysis
Trapezoidal fuzzy weights
Support width
Core width
Trapezoidal area
Euclidean distance between fuzzy numbers
Preservation metrics
Figures

The script generates publication-ready figures, including

Final criteria weights
Scatter plot
Reconstruction error heatmap
Individual error boxplots
Radar chart
Fuzzy distance
Support width comparison
Trapezoidal area comparison



Author
Igor Sena Melo
Military Institute of Engineering (IME)
Rio de Janeiro, Brazil
