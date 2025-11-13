//
//  CustomCell.h
//  HSJoysale
//
//  Created by MAC pro 2.9Ghz on 15/01/24.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface CustomCell : UICollectionViewCell
@property (nonatomic, retain)  UIImageView *ItemImage;
@property (nonatomic, retain) UIImageView *PlaceholderImage;
@property (nonatomic, retain)  UILabel *PostedTime;
@property (nonatomic, retain)  UILabel *productType;
@property (nonatomic ,retain) UILabel *priceLbl;
@property (nonatomic, retain)  UILabel *productTitleLbl;
@property (nonatomic, retain)  UILabel *productLocation;
@property (nonatomic, retain)  UIView *lineView;
@property (nonatomic) int indexpathRow;
@end

NS_ASSUME_NONNULL_END
