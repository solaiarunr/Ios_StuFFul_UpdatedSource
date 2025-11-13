//
//  VideoTableViewCell.h
//  HSJoysale
//
//  Created by MAC pro 2.9Ghz on 21/12/23.
//  Copyright © 2023 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface VideoTableViewCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *productTittleLbl;
@property (weak, nonatomic) IBOutlet UILabel *productPriceLbl;
@property (weak, nonatomic) IBOutlet UIView *playerView;
@property (weak, nonatomic) IBOutlet UIButton *likeBtn;
@property (weak, nonatomic) IBOutlet UIButton *shareBtn;
@property (weak, nonatomic) IBOutlet UIImageView *profileImageView;
@property (weak, nonatomic) IBOutlet UIButton *threedotBtn;
@property (weak, nonatomic) IBOutlet UIView *productView;
@property (weak, nonatomic) IBOutlet UIButton *viewBtn;
@property (weak, nonatomic) IBOutlet UIImageView *playImageView;
@property (weak, nonatomic) IBOutlet UIView *profileView;
@property (weak, nonatomic) IBOutlet UIProgressView *progressView;
@property (weak, nonatomic) IBOutlet UIImageView *thumbImageView;
@property (weak, nonatomic) IBOutlet UILabel *likeCountLbl;
@property (weak, nonatomic) IBOutlet UIView *outerImgView;

// Use strong to retain AVPlayer and AVPlayerLayer
@property (weak, nonatomic, nullable) AVPlayer *avPlayer;
@property (weak, nonatomic, nullable) AVPlayerLayer *playerLayer;

// Use strong for NSTimer and ensure it's properly invalidated when done
@property (weak, nonatomic, nullable) NSTimer *countTimer;
@property (nonatomic) NSInteger startTime;
@property (nonatomic, copy, nullable) NSString *reloadVideo;
@property (nonatomic, copy, nullable) NSString *thumbImage;

// Use strong for UIImageView if it's not being managed by the view hierarchy in Interface Builder
@property (weak, nonatomic) IBOutlet UIImageView *bottomtransperent;

// Declare public methods to control timer and product reloading
- (void)timeProcess;
- (void)reloadProducts;
- (void)configUI;

@end

NS_ASSUME_NONNULL_END
