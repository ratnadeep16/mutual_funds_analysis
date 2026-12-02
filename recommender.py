import pandas as pd
from pathlib import Path

# Dataset path
BASE_DIR = Path(__file__).resolve().parent
DATA_PATH = BASE_DIR / "data" / "processed" / "scheme_performance.csv"

# Risk mapping
RISK_MAPPING = {
    "Low": ["Low"],
    "Moderate": ["Moderate"],
    "High": ["High", "Moderately High", "Very High"]
}


def recommend_funds(risk_appetite):

    risk_appetite = risk_appetite.strip().title()

    if risk_appetite not in RISK_MAPPING:
        print("Invalid input. Choose Low, Moderate or High.")
        return

    # Load dataset
    df = pd.read_csv(DATA_PATH)

    # Clean required columns
    df["sharpe_ratio"] = pd.to_numeric(
        df["sharpe_ratio"], errors="coerce"
    )

    # Filter matching risk grades
    filtered_df = df[
        df["risk_grade"].isin(RISK_MAPPING[risk_appetite])
    ].copy()

    # Remove missing Sharpe values
    filtered_df = filtered_df.dropna(
        subset=["sharpe_ratio"]
    )

    if filtered_df.empty:
        print("No matching funds found.")
        return

    # Rank by Sharpe ratio
    recommendations = (
        filtered_df
        .sort_values("sharpe_ratio", ascending=False)
        .head(3)
    )

    # Display recommendation table
    print(f"\nTop 3 Funds for {risk_appetite} Risk Appetite")
    print("=" * 90)

    print(
        recommendations[
            [
                "scheme_name",
                "risk_grade",
                "sharpe_ratio",
                "return_3yr_pct",
                "std_dev_ann_pct"
            ]
        ].to_string(index=False)
    )

    return recommendations


if __name__ == "__main__":

    print("MUTUAL FUND RECOMMENDER")
    print("Available risk appetites: Low | Moderate | High")

    choice = input("\nEnter your risk appetite: ")

    recommend_funds(choice)