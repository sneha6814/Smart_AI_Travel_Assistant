# recommendations.py
import numpy as np
import pandas as pd
from sklearn.preprocessing import MultiLabelBinarizer
from sklearn.metrics.pairwise import cosine_similarity
from database import fetch_table

def hybrid_recommend(user_id, table_name, top_n=10, alpha=0.5, filters=None):
    items = fetch_table(table_name)
    interactions = fetch_table("user_interactions")

    # ---- Apply Filters ----
    if filters:
        for key, value in filters.items():
            if value is not None and value != "":
                if key == "country" and table_name != "destinations":
                    destinations = fetch_table("destinations")[['id', 'country', 'name']]
                    items = items.merge(destinations, left_on='destination_id',
                                        right_on='id', how='left',
                                        suffixes=('', '_dest'))
                    items = items[items['country'].str.contains(value, case=False, na=False)]
                elif key in items.columns:
                    if isinstance(value, str):
                        items = items[items[key].astype(str).str.contains(value, case=False, na=False)]
                    else:
                        items = items[items[key] <= value]

    # ---- Feature Tagging ----
    if table_name == "destinations":
        items['tag_list'] = items[['country', 'name']].astype(str).agg(','.join, axis=1).str.split(',')
    elif table_name == "hotels":
        items['tag_list'] = items['amenities'].fillna('').str.split(',')
    elif table_name == "restaurants":
        items['tag_list'] = items['cuisine_type'].fillna('').str.split(',')
    elif table_name == "attractions":
        items['tag_list'] = items['category'].fillna('').str.split(',')
    else:
        items['tag_list'] = [[]] * len(items)

    if table_name in ["hotels", "restaurants", "attractions"]:
        destinations = fetch_table("destinations")[['id', 'name']]
        items = items.merge(
            destinations,
            left_on='destination_id',
            right_on='id',
            how='left',
            suffixes=('', '_dest')
        )
        items['destination_name'] = items['name_dest']
        items.drop(columns=['id_dest', 'name_dest'], inplace=True)

    mlb = MultiLabelBinarizer()
    tag_matrix = mlb.fit_transform(items['tag_list'])

    # ---- Content-based scores ----
    user_items = interactions[
        (interactions['user_id'] == user_id) &
        (interactions['item_type'] == table_name)
    ]

    if not user_items.empty:
        liked_ids = user_items['item_id'].tolist()
        liked_matrix = tag_matrix[[items.index[items['id'] == i][0]
                                   for i in liked_ids if i in items['id'].values]]

        cb_scores = cosine_similarity(tag_matrix, liked_matrix).mean(axis=1) \
            if liked_matrix.size > 0 else np.zeros(len(items))
    else:
        items = items.sample(frac=1).reset_index(drop=True)
        cb_scores = np.zeros(len(items))

    # ---- Collaborative Filtering ----
    pivot = interactions[interactions['item_type'] == table_name] \
        .pivot_table(index='user_id', columns='item_id',
                      values='rating', fill_value=0)

    if user_id in pivot.index:
        user_vec = pivot.loc[user_id].values.reshape(1, -1)
        cf_scores = cosine_similarity(pivot.T, user_vec.T).flatten()
        cf_scores = cf_scores / cf_scores.max() if cf_scores.max() > 0 else cf_scores
        cf_scores = items['id'].map(dict(zip(pivot.columns, cf_scores))).fillna(0).values
    else:
        cf_scores = np.zeros(len(items))

    # ---- Combine Scores ----
    if cb_scores.max() > 0: cb_scores /= cb_scores.max()
    if cf_scores.max() > 0: cf_scores /= cf_scores.max()

    items['score'] = 0.5 * cb_scores + 0.5 * cf_scores

    return items.sort_values('score', ascending=False).head(top_n).to_dict(orient='records')
