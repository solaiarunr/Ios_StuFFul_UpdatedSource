//
//  NewvideoTableViewCell.h
//  HSJoysale
//
//  Created by HTS-Air on 04/10/24.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol CollectionViewCellDelegate <NSObject>
- (void)didSelectItemAtIndex:(NSInteger)index;
@end


@interface NewvideoTableViewCell : UITableViewCell <UICollectionViewDelegate, UICollectionViewDataSource>{
    
    AppDelegate * delegate; //Access Appdelegate Datas

}
@property (nonatomic, assign) NSInteger currentRow;
@property (nonatomic, weak) id<CollectionViewCellDelegate> delegate;

@property (nonatomic, retain) UICollectionView *categoryCollectionView;
@property (nonatomic, retain) NSArray *categoryData;

- (void)setCategoryData:(NSArray *)data;


@end

NS_ASSUME_NONNULL_END
