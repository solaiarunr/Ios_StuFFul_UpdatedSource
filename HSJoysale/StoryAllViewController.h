//
//  StoryAllViewController.h
//  HSJoysale
//
//  Created by MAC pro 2.9Ghz on 21/12/23.
//  Copyright © 2023 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "VideoTableViewCell.h"
#import "KOPopupView/KOPopupView.h"

NS_ASSUME_NONNULL_BEGIN

@interface StoryAllViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>{
    AppDelegate * delegate;
    int detailSelectedIndex;
    BOOL Likeflag;
    BOOL morePopUpEnable;
    NSMutableArray * detailItemsArray; //store current item details
  //  NSMutableArray * hts_videoParamsArray; // Its used to store params datas
    BOOL sold;
    BOOL itemEnableFlag;
    UILabel * reportItemLabel;
    UIButton * reportUsButton;
    UIButton * reportBtn;
    
    //MARK: Make an offer
    IBOutlet UIView *makeAnOfferBG;
    IBOutlet UIImageView *makeAnOffUserImageView;
    IBOutlet UIButton *makeOffbgBtn;
    IBOutlet UIButton *makeoffersendBtn;
    IBOutlet UILabel *makeANOfferUserNameLabel;
    IBOutlet UITextView *makeAnOfferTxtView;
    IBOutlet UITextField *typeYourOfferTxtView;
    IBOutlet UILabel * lblPlaceholder;
    
}

@property (weak, nonatomic) IBOutlet UITableView *VideotableView;
@property (weak, nonatomic) IBOutlet UIButton *backBtn;
@property (nonatomic, weak) NSString *videoId;
@property (nonatomic, weak) NSString *hts_Video_passingParams;
@property (nonatomic, weak) NSMutableArray *videoArray;
@property (nonatomic, weak) NSString *playback_url;
@property (nonatomic, weak) NSString *searchyes;
@property (nonatomic, weak) NSString *limityes;
@property (nonatomic, weak) NSString *fromNav;
@property (nonatomic, weak) NSString *type;
@property (nonatomic, weak) NSString *itsLiked;
@property (nonatomic, weak) NSString *itsUnLiked;
@property (nonatomic) bool isFailed;

//store thumb image to prevent reload black screen
@property (nonatomic, strong) UIImage *lastThumImage;

-(void) detailPageArray:(NSMutableArray*)locdetailPageArray selectedIndex:(int)selectedIndex;
//- (void)stopAllPlayer;
- (void)afterloading;

@property (nonatomic, assign) NSInteger isStopPlayer;
@property (nonatomic, weak) NSIndexPath *currentPlayerIndex;
@property (nonatomic, assign) BOOL isPlayVideo;
@property (nonatomic, weak, nullable) NSTimer *timer;
@property (nonatomic, weak, nullable) NSTimer *progressTimer;
@property (nonatomic, weak) KOPopupView *popup;
@property (nonatomic, weak) NSMutableArray *hts_videoParamsArray;




@end

NS_ASSUME_NONNULL_END
