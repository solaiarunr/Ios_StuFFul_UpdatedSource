//
//  VideoTableViewCell.m
//  HSJoysale
//
//  Created by MAC pro 2.9Ghz on 21/12/23.
//  Copyright © 2023 Hitasoft. All rights reserved.
//

#import "VideoTableViewCell.h"
#import <AVFoundation/AVFoundation.h>

@implementation VideoTableViewCell
@synthesize playerView;
@synthesize productView;
@synthesize productTittleLbl;
@synthesize productPriceLbl;
@synthesize likeBtn;
@synthesize profileImageView;
@synthesize shareBtn;
@synthesize threedotBtn;
@synthesize viewBtn;
@synthesize playerLayer;
@synthesize avPlayer;
@synthesize profileView;
@synthesize progressView;
@synthesize thumbImage;
@synthesize likeCountLbl;

- (void)awakeFromNib {
    [super awakeFromNib];
    [self configUI];
    UITapGestureRecognizer *tapGesture = [[[UITapGestureRecognizer alloc] initWithTarget:self
                                                                                  action:@selector(gestureAction:)]autorelease];
    [playerView addGestureRecognizer:tapGesture];
}

- (void)gestureAction:(UITapGestureRecognizer *)sender {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    [UIView animateWithDuration:0.2 delay:0.1 options:UIViewAnimationOptionCurveEaseIn animations:^{
//        collectionView.hidden = NO;
    } completion:nil];
    [self timeProcess];

    if (weakSelf.avPlayer && weakSelf.avPlayer.rate > 0) {
        [weakSelf.avPlayer pause];
        weakSelf.playImageView.hidden = NO;
    } else {
        [weakSelf.avPlayer play];
        weakSelf.playImageView.hidden = YES;
    }
}
- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    [weakSelf.countTimer invalidate];
}
- (void)updateTimer {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
//    NSLog(@"time_manage:%ld", (long)weakSelf.startTime);
    weakSelf.startTime += 1;

    if (weakSelf.startTime % 5 == 0) {
        [UIView animateWithDuration:0.2 delay:0.1 options:UIViewAnimationOptionCurveEaseOut animations:^{
            [weakSelf.countTimer invalidate];
        } completion:nil];
    }
}

- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate {
    [self timeProcess];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    playerLayer.frame = playerView.bounds;
}

- (void)layoutIfNeeded {
    [super layoutIfNeeded];
    playerLayer.frame = playerView.bounds;
}

- (void)configUI {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    avPlayer.automaticallyWaitsToMinimizeStalling = NO;
    
    //Silent Mode Audio Playing
    NSError *error = nil;
    [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback error:&error];
    [[AVAudioSession sharedInstance] setActive:YES error:&error];

    [progressView setProgress:0.0 animated:NO];
    weakSelf.playImageView.hidden = YES;
    progressView.hidden = YES;
    [productView setBackgroundColor:AppThemeColor];
    
//    [weakSelf.thumbImageView sd_setImageWithURL:[NSURL URLWithString:thumbImage] placeholderImage:nil];

//    dispatch_async(dispatch_get_main_queue(), ^{
        [likeBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [likeBtn setImage:[[UIImage imageNamed:@"like_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
//    });
//    [likeBtn.layer setCornerRadius:likeBtn.frame.size.height/2];
//    [likeBtn.layer setMasksToBounds:NO];
//    [likeBtn.layer setShadowOffset:CGSizeMake(.0f,2.5f)];
//    [likeBtn.layer setShadowRadius:1.5f];
//    [likeBtn.layer setShadowOpacity:.9f];
//    [likeBtn.layer setShadowColor:[UIColor colorWithRed:176.f/255.f green:199.f/255.f blue:226.f/255.f alpha:1.f].CGColor];
//    [likeBtn.layer setShadowPath:[UIBezierPath bezierPathWithRect:likeBtn.bounds].CGPath];
    
//    likeBtn.layer.shadowRadius  = likeBtn.frame.size.height/2;
//    likeBtn.layer.shadowColor   = [UIColor colorWithRed:176.f/255.f green:199.f/255.f blue:226.f/255.f alpha:1.f].CGColor;
//    likeBtn.layer.shadowOffset  = CGSizeMake(.0f,2.5f);
//    likeBtn.layer.shadowOpacity = 0.9f;
//    likeBtn.layer.masksToBounds = NO;
//
//    UIEdgeInsets shadowInsets     = UIEdgeInsetsMake(0, 0, 0, 0);
//    UIBezierPath *shadowPath      = [UIBezierPath bezierPathWithRect:UIEdgeInsetsInsetRect(likeBtn.bounds, shadowInsets)];
//    likeBtn.layer.shadowPath    = shadowPath.CGPath;
//
//    dispatch_async(dispatch_get_main_queue(), ^{
        
        [shareBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [shareBtn setImage:[[UIImage imageNamed:@"share_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
        
        [threedotBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [threedotBtn setImage:[[UIImage imageNamed:@"option_black_dropshadow.png"]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal] forState:UIControlStateNormal];
        
        [likeCountLbl setText:@""];
        [likeCountLbl setTextColor:[UIColor whiteColor]];
        [likeCountLbl setFont:[UIFont fontWithName:appFontRegular size:17]];
        [likeCountLbl setTextAlignment:NSTextAlignmentCenter];
        
        [viewBtn.titleLabel setFont:ButtonFont];
        
//    });
    
    [self reloadProducts];

}

- (void)prepareForReuse {
    [super prepareForReuse];
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    playerView.layer.sublayers = nil;
    [progressView setProgress:0.0 animated:NO];
    // Clean up video player resources
    [avPlayer pause];
    avPlayer = nil;
    [playerLayer removeFromSuperlayer];
    playerLayer = nil;
    
    // Reset image view --> BackBtnTapped Black Screen, No Need set nil for this case
//    weakSelf.thumbImageView.image = nil;
    productTittleLbl.text = @"";
    productPriceLbl.text = @"";
}

- (void)reloadProducts {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    if ([weakSelf.reloadVideo isEqualToString:@"yes"]) {
        if (weakSelf.startTime % 5 == 0) {
            [UIView animateWithDuration:0.2 delay:0.1 options:UIViewAnimationOptionCurveEaseOut animations:^{
                [weakSelf.countTimer invalidate];
            } completion:nil];
        }
    } else if ([weakSelf.reloadVideo isEqualToString:@"no"]) {
        [UIView animateWithDuration:0.2 delay:0.1 options:UIViewAnimationOptionCurveEaseIn animations:^{
            
        } completion:nil];
    } else {
        // Handle other cases if needed
    }
    playerLayer.frame = playerView.bounds;
//    dispatch_async(dispatch_get_main_queue(), ^{
//        playerLayer.frame = playerView.bounds;
//    });
}

- (void)timeProcess {
    __weak typeof(self) weakSelf = self;  // Create a weak reference to self
    [weakSelf.countTimer invalidate];
    weakSelf.startTime = 0;
    [self updateTimer];
    weakSelf.countTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(updateTimer) userInfo:nil repeats:YES];
}

//- (void)dealloc {
//    [weakSelf.bottomtransperent release];
//    [weakSelf.outerImgView release];
//    [super dealloc];
//}
@end

