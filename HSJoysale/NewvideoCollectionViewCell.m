//
//  NewvideoCollectionViewCell.m
//  HSJoysale
//
//  Created by HTS-Air on 04/10/24.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

#import "NewvideoCollectionViewCell.h"

@implementation NewvideoCollectionViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupViews];
    }
    return self;
}

- (void)setupViews {
    // Setup category image view
    self.categoryImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 50, 50)];
    self.categoryImageView.center = CGPointMake(self.contentView.frame.size.width / 2,35);
    self.categoryImageView.contentMode = UIViewContentModeScaleAspectFit;
    self.categoryImageView.layer.cornerRadius = 25;
    self.categoryImageView.layer.masksToBounds = YES;
    [self.contentView addSubview:self.categoryImageView];

    // Setup category label
//    self.categoryLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 50, self.contentView.frame.size.width, 30)];
    self.categoryLabel = [[UILabel alloc] initWithFrame:CGRectMake(0,
        CGRectGetMaxY(self.categoryImageView.frame), // 10 points below the image view
        self.contentView.frame.size.width, 30)];

    self.categoryLabel.font = [UIFont systemFontOfSize:14];
    self.categoryLabel.textColor = [UIColor blackColor];
    self.categoryLabel.textAlignment = NSTextAlignmentCenter;
    self.categoryLabel.numberOfLines = 2;
    [self.contentView addSubview:self.categoryLabel];
}

- (void)configureWithImageURL:(NSString *)imageURL categoryName:(NSString *)categoryName {
    // Load image with SDWebImage and set placeholder
    [self.categoryImageView sd_setImageWithURL:[NSURL URLWithString:imageURL]
                              placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    
    // Set category name
    self.categoryLabel.text = categoryName;
}

@end
