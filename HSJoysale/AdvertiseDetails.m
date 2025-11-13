//
//  AdvertiseDetails.m
//  HSJoysale
//
//  Created by HTS-Product on 23/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "AdvertiseDetails.h"

@interface AdvertiseDetails ()<UIScrollViewDelegate>

@end

@implementation AdvertiseDetails

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    [self initialSetup];
}


-(void) viewWillAppear:(BOOL)animated{
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    [self setNeedsStatusBarAppearanceUpdate];
    
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
    [self.navigationController setNavigationBarHidden:NO];
    [self barButtonFunction];
    [super viewWillAppear:YES];
}

#pragma mark - config initia set up
-(void)initialSetup{
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    self.view.backgroundColor = lineviewColor;
    [self configDesign];
}

#pragma mark - Navigation Items

-(void) barButtonFunction
{

    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor clearColor]];
    
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -10;
    }
    
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * titleName = [[[UILabel alloc]init]autorelease];
    [titleName setText:[self convertLocal:[self.adDict valueForKey:@"posted_date"] format:@"MMMM dd yyyy"]];
    [titleName setTextColor:[UIColor blackColor]];
    [titleName setBackgroundColor:clearcolor];
    [titleName setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleName setFrame:CGRectMake(0,5,delegate.windowWidth,34)];
    [titleName setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:titleName];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark ButtonAction
-(void) backBtnClicked{
    [self.navigationController popViewControllerAnimated:YES];
}
-(void)configDesign{
    UIScrollView * imgScrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
    [imgScrollView setContentSize:CGSizeMake(delegate.windowWidth*2, 200)];
    [imgScrollView setPagingEnabled:true];
    imgScrollView.showsVerticalScrollIndicator = NO;
    imgScrollView.showsHorizontalScrollIndicator = NO;
    [imgScrollView setBounces:NO];
    
    UIImageView * webbannerImgView = [[[UIImageView alloc]init]autorelease];
    [webbannerImgView setContentMode:UIViewContentModeScaleAspectFill];
    webbannerImgView.layer.masksToBounds=YES;
    [webbannerImgView setFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
    [webbannerImgView sd_setImageWithURL:[NSURL URLWithString:[self.adDict objectForKey:@"web_banner_url"]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    [imgScrollView addSubview:webbannerImgView];
    [webbannerImgView setUserInteractionEnabled:YES];
    UITapGestureRecognizer *webimagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(webgesterAction:)];
    
    [webbannerImgView addGestureRecognizer:webimagegesture];
    
    UIImageView * appbannerImgView = [[[UIImageView alloc]init]autorelease];
    [appbannerImgView setContentMode:UIViewContentModeScaleAspectFill];
    appbannerImgView.layer.masksToBounds=YES;
    [appbannerImgView setFrame:CGRectMake(delegate.windowWidth, 0, delegate.windowWidth, 200)];
    [appbannerImgView sd_setImageWithURL:[NSURL URLWithString:[self.adDict objectForKey:@"app_banner_url"]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    [imgScrollView addSubview:appbannerImgView];
    
    imgScrollView.delegate = self;
    [self.view addSubview:imgScrollView];
    
    [appbannerImgView setUserInteractionEnabled:YES];
    UITapGestureRecognizer *imagegesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(appgesterAction:)];
    [appbannerImgView addGestureRecognizer:imagegesture];
    
    
    UIView * countView = [[UIView alloc] init];
    countView.frame = CGRectMake(12, 150, 70, 30);
    countView.backgroundColor = LightBlackBGcolor;
    countView.layer.cornerRadius = 15.0f;
    countView.clipsToBounds = true;
    
    UIImageView * countIcon = [[UIImageView alloc] initWithFrame:CGRectMake(10, 7.5, 15, 15)];
    countIcon.image = [UIImage imageNamed:@"photo_count.png"];
    countIcon.contentMode = UIViewContentModeScaleAspectFit;
    [countView addSubview:countIcon];
    
    galleryCountLbl = [[UILabel alloc] initWithFrame:CGRectMake(35, 0, 40, 30)];
    galleryCountLbl.text = [NSString stringWithFormat:@"1/2"];
    [galleryCountLbl setTextColor:[UIColor whiteColor]];
    [galleryCountLbl setTextAlignment:NSTextAlignmentLeft];
    [galleryCountLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
    [countView addSubview:galleryCountLbl];
    [self.view addSubview:countView];

    
    UIView * contentView = [[UIView alloc] initWithFrame:CGRectMake(0, 200, delegate.windowWidth, 265)];
    contentView.backgroundColor = whitecolor;
    //price
    UILabel * paidAmtLbl = [[[UILabel alloc] init] autorelease];
    [paidAmtLbl setText:[delegate.languageDict objectForKey:@"Paid_amount"]];
    [paidAmtLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [paidAmtLbl setTextColor:filterHeadercolor];
    [paidAmtLbl setFrame:CGRectMake(10, 20, delegate.windowWidth-20, 20)];
    [contentView addSubview:paidAmtLbl];
  
    UILabel * priceLbl = [[[UILabel alloc] init] autorelease];
    [priceLbl setText:[NSString stringWithFormat:@"%@%@",[self.adDict valueForKey:@"currency_symbol"],[self.adDict valueForKey:@"price"]]];
    [priceLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
    [priceLbl setTextColor:headercolor];
    [priceLbl setFrame:CGRectMake(10, 38, delegate.windowWidth-20, 30)];
    [contentView addSubview:priceLbl];
    
    //transaction id
    UILabel * transactionidLbl = [[[UILabel alloc] init] autorelease];
    [transactionidLbl setText:[delegate.languageDict objectForKey:@"Transaction_id"]];
    [transactionidLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [transactionidLbl setTextColor:filterHeadercolor];
    [transactionidLbl setFrame:CGRectMake(10, 80, delegate.windowWidth-20, 20)];
    [contentView addSubview:transactionidLbl];
    
    UILabel * idLbl = [[[UILabel alloc] init] autorelease];
    [idLbl setText:[self.adDict valueForKey:@"transaction_id"]];
    [idLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
    [idLbl setTextColor:headercolor];
    [idLbl setFrame:CGRectMake(10, 98, delegate.windowWidth-20, 30)];
    [contentView addSubview:idLbl];
    
    //validity
    UILabel * validityLbl = [[[UILabel alloc] init] autorelease];
    [validityLbl setText:[delegate.languageDict objectForKey:@"up_to"]];
    [validityLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [validityLbl setTextColor:filterHeadercolor];
    [validityLbl setFrame:CGRectMake(10, 140, delegate.windowWidth-20, 20)];
    [contentView addSubview:validityLbl];
    
    UILabel * valdity = [[[UILabel alloc] init] autorelease];
    [valdity setText:[NSString stringWithFormat:@"%@ to %@",[self convertLocal:[self.adDict valueForKey:@"start_date"] format:@"MMMM dd yyyy"],[self convertLocal:[self.adDict valueForKey:@"end_date"] format:@"MMMM dd yyyy"]]];
    [valdity setFont:[UIFont fontWithName:appFontRegular size:18]];
    [valdity setTextColor:headercolor];
    [valdity setFrame:CGRectMake(10, 158, delegate.windowWidth-20, 30)];
    [contentView addSubview:valdity];
    
    //status
    UILabel * statusLbl = [[[UILabel alloc] init] autorelease];
    [statusLbl setText:[delegate.languageDict objectForKey:@"Status"]];
    [statusLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
    [statusLbl setTextColor:filterHeadercolor];
    [statusLbl setFrame:CGRectMake(10, 200, delegate.windowWidth-20, 20)];
    [contentView addSubview:statusLbl];
    
    UILabel * status = [[[UILabel alloc] init] autorelease];
    [status setFont:[UIFont fontWithName:appFontRegular size:18]];
    if ([[self.adDict valueForKey:@"approve_status"] isEqualToString:@"approved"]){
        [status setTextColor:green_color];
        [status setText:[delegate.languageDict valueForKey:@"approved"]];
    }else if ([[self.adDict valueForKey:@"approve_status"] isEqualToString:@"Pending"]){
        [status setTextColor:bluecolor];
        [status setText:[delegate.languageDict valueForKey:@"pending"]];
    }else{
        [status setTextColor:redcolor];
        [status setText:[[self.adDict valueForKey:@"approve_status"] capitalizedString]];
    }
    [status setFrame:CGRectMake(10, 218, delegate.windowWidth-20, 30)];
    [contentView addSubview:status];
    [self.view addSubview:contentView];
    
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        [statusLbl setTextAlignment:NSTextAlignmentRight];
        [status setTextAlignment:NSTextAlignmentRight];
        [valdity setTextAlignment:NSTextAlignmentRight];
         [validityLbl setTextAlignment:NSTextAlignmentRight];
         [idLbl setTextAlignment:NSTextAlignmentRight];
         [transactionidLbl setTextAlignment:NSTextAlignmentRight];
         [priceLbl setTextAlignment:NSTextAlignmentRight];
         [paidAmtLbl setTextAlignment:NSTextAlignmentRight];

    }
}

#pragma  mark - Scroll Delegate

-(void) scrollViewDidScroll:(UIScrollView *)scrollView
{
        int page;
        CGFloat pageWidth = scrollView.frame.size.width;
        page = floor((scrollView.contentOffset.x - pageWidth / 2) / pageWidth)+1;
    if (scrollView.contentOffset.x >= delegate.windowWidth) {
        galleryCountLbl.text = [NSString stringWithFormat:@"2/2"];
    }else{
        galleryCountLbl.text = [NSString stringWithFormat:@"1/2"];
    }
    
    
}
#pragma mark - View Item image
-(void)appgesterAction:(UITapGestureRecognizer *) sender
{
    NSMutableArray * array = [[NSMutableArray new] autorelease];
    [array addObject:[self.adDict objectForKey:@"app_banner_url"]];
    [array addObject:[self.adDict objectForKey:@"web_banner_url"]];

    NSMutableArray *photosarray = [[NSMutableArray new] autorelease];
    [photosarray addObjectsFromArray:[IDMPhoto photosWithURLs:array]];
    IDMPhotoBrowser *browser = [[[IDMPhotoBrowser alloc] initWithPhotos:photosarray] autorelease];
    browser.delegate = self;
    browser.displayCounterLabel = YES;
    browser.displayActionButton = NO;
    browser.displayDoneButton = YES;
//    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateNormal];
//    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateSelected];
    [self.view.window.rootViewController presentViewController:browser animated:YES completion:nil];
}

#pragma mark - View Item image
-(void)webgesterAction:(UITapGestureRecognizer *) sender
{
    NSMutableArray * array = [[NSMutableArray new] autorelease];
    [array addObject:[self.adDict objectForKey:@"web_banner_url"]];
    [array addObject:[self.adDict objectForKey:@"app_banner_url"]];
    
    NSMutableArray *photosarray = [[NSMutableArray new] autorelease];
    [photosarray addObjectsFromArray:[IDMPhoto photosWithURLs:array]];
    IDMPhotoBrowser *browser = [[[IDMPhotoBrowser alloc] initWithPhotos:photosarray] autorelease];
    browser.delegate = self;
    browser.displayCounterLabel = YES;
    browser.displayActionButton = NO;
    browser.displayDoneButton = YES;
//    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateNormal];
//    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateSelected];
    [self.view.window.rootViewController presentViewController:browser animated:YES completion:nil];
}
-(NSString *)convertLocal:(NSString *)strDate format:(NSString *)format
{
    NSDateFormatter *dtFormat = [[NSDateFormatter alloc] init];
    [dtFormat setDateFormat:@"yyyy-MM-dd"]; //'T'HH:mm:ss.SSSZ
    [dtFormat setTimeZone:[NSTimeZone timeZoneWithAbbreviation:@"UTC"]];
    NSDate *aDate = [dtFormat dateFromString:strDate];
    
    [dtFormat setDateFormat:format];
    [dtFormat setTimeZone:[NSTimeZone systemTimeZone]];
    
    return [dtFormat stringFromDate:aDate];
}

@end
