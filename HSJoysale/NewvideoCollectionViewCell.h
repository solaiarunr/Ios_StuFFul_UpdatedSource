//
//  NewvideoCollectionViewCell.h
//  HSJoysale
//
//  Created by HTS-Air on 04/10/24.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NewvideoCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong) UIImageView *categoryImageView;
@property (nonatomic, strong) UILabel *categoryLabel;

- (void)configureWithImageURL:(NSString *)imageURL categoryName:(NSString *)categoryName;

@end

NS_ASSUME_NONNULL_END
