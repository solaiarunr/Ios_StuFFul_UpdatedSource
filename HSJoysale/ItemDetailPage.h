//
//  ItemDetailPage.h
//  HSJoysale
//
//  Created by BTMANI on 02/09/14.
//  Copyright (c) 2014 BTMANI. All rights reserved.
//
// solai
#import <UIKit/UIKit.h>
#import "OmniGrid.h"
#import "CreateExchangePage.h"
#import "SMPageControl.h"
#import "KOPopupView/KOPopupView.h"
#import "IDMPhotoBrowser/IDMPhotoBrowser.h"
#import "BLMultiColorLoader.h"
//#import <youtube_ios_player_helper/YTPlayerView.h>
#import <YoutubePlayer_in_WKWebView/WKYTPlayerView.h>
#import <GoogleMobileAds/GADInterstitial.h>
#import <GoogleMobileAds/GoogleMobileAds.h>

@import SocketIO;
@interface ItemDetailPage : UIViewController<UIScrollViewDelegate,OmniGridViewDelegate,UITableViewDataSource,UITableViewDelegate,UITextViewDelegate,UITextFieldDelegate, UIGestureRecognizerDelegate,IDMPhotoBrowserDelegate,UINavigationControllerDelegate,UITextViewDelegate,WKYTPlayerViewDelegate,UIDocumentInteractionControllerDelegate,GADBannerViewDelegate>{
    
    //Class object declaration
    
    AppDelegate * delegate;
    //SocketIO *socketIO; //Socket IO is used of chatting
    OmniGridView * moreItemsgridView; //For display more from this user items
    OmniGridView * relatedItemsgridView; //For display more from this user items

    
    //Variable declaration
    
    NSMutableArray * locationnameArray; //Store location Details
    NSMutableArray * moreItemsArray; //store more from this user items
    NSMutableArray * relatedItemsArray; //related products
    NSMutableArray * detailItemsArray; //store current item details
    NSMutableArray * currentItemsArray; //store current item details
    NSMutableArray * StreamPlayImageArray; //store one Thumb_image & 5 product_image
    NSDateFormatter *dateFormatter;
    NSDateFormatter *dateFormatter1;
    NSString * chatIDValue;
    int selectedIndexvalue; //for selected index in homearray
    int detailSelectedIndex; //for selected index in homearray
    int pagenumber;
    float itemimageHeight;
    BOOL reloadFlag;
    BOOL isValidYoutubeLink;

    BOOL buttonFlashing;
    BOOL buyNowFlag;
    BOOL itemEnableFlag;
    BOOL callSimilarDataFunction;
    BOOL morePopUpEnable;
    BOOL moreItemDetailEnable;
    BOOL insightPromotion;
    BOOL sold;
    UILabel * itemNameLabel;
    //UI Declaration
    
    IBOutlet UIView *makeAnView;
    IBOutlet UIScrollView * mainPageScrollView; // Main page scroll view
    IBOutlet UIView *makeAnOfferBG;
    IBOutlet UIImageView *makeAnOffUserImageView;
    IBOutlet UIButton *makeOffbgBtn;
    IBOutlet UIButton *makeoffersendBtn;
    IBOutlet UILabel *makeANOfferUserNameLabel;
    IBOutlet UITextView *makeAnOfferTxtView;
    IBOutlet UITextField *typeYourOfferTxtView;
    IBOutlet UILabel * lblPlaceholder;
    UIScrollView * itemImageScrollView; //Item Image scroll view
    UILabel * likeCountLbl;
    UILabel * reportItemLabel;
    UILabel * galleryCountLbl;

    UIButton * likeButton;
    UIButton * reportUsButton;
    UIButton * reportBtn;
    UIButton * backBtn;
    UIView * moreItemsView;
    UIView * relatedItemsView;
    UIView * itemDescribtionView;
    UIView * ItemTitleView;
    UIView * buttonsView;
    UIView * timeDisplayView;
    UIView * locationandUserView;
    UIView * itemDetailsView;
    UIView * MoreViewPopup;
    UIView * contactSellerView;
    UIView *bannerMainView;
    NSString * adsenseid;
    NSString * adsensenable;
    BOOL Likeflag;
    AppDelegate *theApp;

    NSUInteger dotLocation;
    
}
-(void) detailPageArray:(NSMutableArray*)locdetailPageArray selectedIndex:(int)selectedIndex;
@property (retain, nonatomic) IBOutlet WKYTPlayerView *playerView;
@property(nonatomic, strong) UIDocumentInteractionController *docController;
@property (nonatomic, strong) NSString *product_Id;
@property (nonatomic, strong) NSString *seller_Id;
@property (nonatomic, strong) NSString *category_id;
@property (nonatomic, strong) NSString *subcategory_id;
@property (nonatomic, strong) NSString *videoPage;
@property (nonatomic, strong) NSString *productName;
@property (nonatomic, strong) NSString *productPrice;
@property (nonatomic, strong) NSString *stream_thum;
@property (nonatomic, strong) NSString *stream_url;
@property (nonatomic, strong) NSString *itemPage;
@property (nonatomic, strong) NSString *video_id;
@property (nonatomic, strong) NSString *itsLiked;
@property (nonatomic) BOOL isfromStory;

- (IBAction)closeMakeOffPopupButton:(id)sender;
- (IBAction)makeOfferSendButton:(id)sender;
@property (retain, nonatomic) IBOutlet UIView *offerCustomView;

@property (nonatomic, strong) KOPopupView *popup;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *buyNowmultiColorLoader;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *moreItemLoader;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *relatedItemLoader;
@property (strong, nonatomic) IBOutlet GADBannerView *bannerView1;

@property (nonatomic, copy, nullable) void (^refreshInfo)(BOOL shouldRefresh);
@end
