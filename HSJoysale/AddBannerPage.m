//
//  AddBannerPage.m
//  HSJoysale
//
//  Created by HTS-Product on 12/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import "AddBannerPage.h"
#import "EditProfileImagePage.h"
#import "IQKeyboardManager/IQKeyboardManager.h"
#import "UILabel+Boldify.h"
#import "ThawaniPaymentPage.h"

static const CGFloat KEYBOARD_ANIMATION_DURATION = 0.3;
static const CGFloat MINIMUM_SCROLL_FRACTION = 0.2;
static const CGFloat MAXIMUM_SCROLL_FRACTION = 0.8;
static const CGFloat PORTRAIT_KEYBOARD_HEIGHT = 216;
static const CGFloat LANDSCAPE_KEYBOARD_HEIGHT = 162;
CGFloat animatedDistance;

@interface AddBannerPage ()<UINavigationControllerDelegate,UIImagePickerControllerDelegate,UIActionSheetDelegate,UITextFieldDelegate>
{
    UIScrollView *scrlView;
    
}
@end

@implementation AddBannerPage


- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
    [self initialSetup];
}


-(void) viewWillAppear:(BOOL)animated{
    [[IQKeyboardManager sharedManager] setEnable:true];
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
    
}
-(void)setInfo:(NSDictionary * )info{
    self.infoDict = [[NSDictionary alloc] init];
    self.infoDict = info;
    [self configDesign];
    [self getBraintreeToken];
}

#pragma mark - Navigation Items

-(void) barButtonFunction
{
    
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor clearColor]];
    
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7){
        negativeSpacer.width = -20;
    }else{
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
    
    UILabel * UserName = [[[UILabel alloc]init]autorelease];
    [UserName setText:[delegate.languageDict valueForKey:@"ad_banner"]];
    [UserName setTextColor:[UIColor whiteColor]];
    [UserName setBackgroundColor:clearcolor];
    [UserName setFont:[UIFont fontWithName:appFontRegular size:20]];
    [UserName setFrame:CGRectMake(0,5,delegate.windowWidth,34)];
    [UserName setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:UserName];
    
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark ButtonAction
-(void) backBtnClicked{
    [self.navigationController popViewControllerAnimated:YES];
}


-(void)configDesign{
    [self showDatePicker];
    if (@available(iOS 13.4, *)) {
           startDatePicker.preferredDatePickerStyle = UIDatePickerStyleWheels;
           endDatePicker.preferredDatePickerStyle = UIDatePickerStyleWheels;
       } else {
           // Fallback on earlier versions
       }
    self.view.backgroundColor = lineviewColor;
    scrlView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [scrlView setBackgroundColor:lineviewColor];
    [self.view addSubview:scrlView];
    
    CGFloat width = (delegate.windowWidth-30)/2;
    webImgView = [[UIImageView alloc] initWithFrame:CGRectMake(10, 10, width, 100)];
    [webImgView setContentMode:UIViewContentModeScaleAspectFill];
    [webImgView setBackgroundColor:whitecolor];
    webImgView.layer.cornerRadius = 5.0f;
    webImgView.clipsToBounds = TRUE;
    [scrlView addSubview:webImgView];
    
    webBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [webBtn setFrame:CGRectMake(10, 10, width, 100)];
    [webBtn setImage:[UIImage imageNamed:@"plus_sign.png"] forState:UIControlStateNormal];
    [webBtn setImageEdgeInsets:UIEdgeInsetsMake(20, 55, 20, 55)];
    [webBtn addTarget:self action:@selector(addWebImg:) forControlEvents:UIControlEventTouchUpInside];
    [scrlView addSubview:webBtn];
    
    webCloseBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [webCloseBtn setFrame:CGRectMake(width-25, 20, 25, 25)];
    [webCloseBtn setImage:[UIImage imageNamed:@"delete.png"] forState:UIControlStateNormal];
    [webCloseBtn addTarget:self action:@selector(deleteWebImg:) forControlEvents:UIControlEventTouchUpInside];
    [scrlView addSubview:webCloseBtn];
    
    
    webInfoLbl = [[UILabel alloc]initWithFrame:CGRectMake(10,115,width,30)];
    [webInfoLbl setText:[delegate.languageDict valueForKey:@"web_banner_size"]];
    [webInfoLbl setTextColor:headercolor];
    [webInfoLbl setBackgroundColor:clearcolor];
    [webInfoLbl setFont:[UIFont fontWithName:appFontRegular size:10]];
    [webInfoLbl setTextAlignment:NSTextAlignmentCenter];
    [scrlView addSubview:webInfoLbl];
    
    //app image view
    appImgView = [[UIImageView alloc] initWithFrame:CGRectMake(webImgView.frame.origin.x+width+10, 10, width, 100)];
    [appImgView setContentMode:UIViewContentModeScaleAspectFill];
    [appImgView setBackgroundColor:whitecolor];
    appImgView.layer.cornerRadius = 5.0f;
    appImgView.clipsToBounds = TRUE;
    [scrlView addSubview:appImgView];
    
    
    appBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [appBtn setFrame:CGRectMake(webImgView.frame.origin.x+width+10, 10, width, 100)];
    [appBtn setImage:[UIImage imageNamed:@"plus_sign.png"] forState:UIControlStateNormal];
    [appBtn setImageEdgeInsets:UIEdgeInsetsMake(20, 55, 20, 55)];
    [appBtn addTarget:self action:@selector(addAppImg:) forControlEvents:UIControlEventTouchUpInside];
    [scrlView addSubview:appBtn];
    
    appCloseBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [appCloseBtn setFrame:CGRectMake(delegate.windowWidth-45, 20, 25, 25)];
    [appCloseBtn setImage:[UIImage imageNamed:@"delete.png"] forState:UIControlStateNormal];
    [appCloseBtn addTarget:self action:@selector(deleteAppImg:) forControlEvents:UIControlEventTouchUpInside];
    [scrlView addSubview:appCloseBtn];
    
    appInfoLbl = [[UILabel alloc]initWithFrame:CGRectMake(webImgView.frame.origin.x+width+10, 115, width, 30)];
    [appInfoLbl setText:[delegate.languageDict valueForKey:@"app_banner_size"]];
    [appInfoLbl setTextColor:headercolor];
    [appInfoLbl setBackgroundColor:clearcolor];
    [appInfoLbl setFont:[UIFont fontWithName:appFontRegular size:10]];
    [appInfoLbl setTextAlignment:NSTextAlignmentCenter];
    [scrlView addSubview:appInfoLbl];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        
        webInfoLbl.frame = CGRectMake(webImgView.frame.origin.x+width+10, 115, width, 30);
        [webCloseBtn setFrame:CGRectMake(delegate.windowWidth-45, 20, 25, 25)];
        [webBtn setFrame:CGRectMake(webImgView.frame.origin.x+width+10, 10, width, 100)];
        webImgView.frame = CGRectMake(webImgView.frame.origin.x+width+10, 10, width, 100);
        
        appInfoLbl.frame = CGRectMake(10,115,width,30);
        [appBtn setFrame:CGRectMake(10, 10, width, 100)];
        [appCloseBtn setFrame:CGRectMake(width-25, 20, 25, 25)];
        appImgView.frame = CGRectMake(10, 10, width, 100);
        
    }
    
    // banner link
    
    UILabel * bannerLinkLbl = [[UILabel alloc]initWithFrame:CGRectMake(10, 150, delegate.windowWidth-20, 30)];
    [bannerLinkLbl setText:[[delegate.languageDict valueForKey:@"banner_link"] uppercaseString]];
    [bannerLinkLbl setTextColor:SecondaryTextColor];
    [bannerLinkLbl setBackgroundColor:clearcolor];
    [bannerLinkLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [bannerLinkLbl setTextAlignment:NSTextAlignmentLeft];
    [scrlView addSubview:bannerLinkLbl];
    
    UIView *paddingView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 50)];
    webLinktTF = [[[UITextField alloc] init] autorelease];
    [webLinktTF setFrame:CGRectMake(0, 185, delegate.windowWidth, 50)];
    [webLinktTF setTextColor:Placeholdercolor];
    [webLinktTF setPlaceholder:[delegate.languageDict objectForKey:@"web_link"]];
    [webLinktTF setTextColor:headercolor];
    [webLinktTF setFont:[UIFont fontWithName:appFontRegular size:16]];
    [webLinktTF setDelegate:self];
    [webLinktTF setTextAlignment:NSTextAlignmentLeft];
    [webLinktTF setBackgroundColor:whitecolor];
    [webLinktTF setKeyboardType:UIKeyboardTypeURL];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        webLinktTF.rightView = paddingView;
        webLinktTF.rightViewMode = UITextFieldViewModeAlways;
    }else{
        webLinktTF.leftView = paddingView;
        webLinktTF.leftViewMode = UITextFieldViewModeAlways;
    }
    [scrlView addSubview:webLinktTF];
    
    
    appLinktTF = [[[UITextField alloc] init] autorelease];
    [appLinktTF setFrame:CGRectMake(0, 240, delegate.windowWidth, 50)];
    [appLinktTF setTextColor:Placeholdercolor];
    [appLinktTF setPlaceholder:[delegate.languageDict objectForKey:@"app_link"]];
    [appLinktTF setTextColor:headercolor];
    [appLinktTF setBackgroundColor:whitecolor];
    [appLinktTF setFont:[UIFont fontWithName:appFontRegular size:16]];
    [appLinktTF setDelegate:self];
    [appLinktTF setKeyboardType:UIKeyboardTypeURL];
    
    [appLinktTF setTextAlignment:NSTextAlignmentLeft];
    UIView * appPaddingView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 50)];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        appLinktTF.rightView = appPaddingView;
        appLinktTF.rightViewMode = UITextFieldViewModeAlways;
    }else{
        appLinktTF.leftView = appPaddingView;
        appLinktTF.leftViewMode = UITextFieldViewModeAlways;
    }
    [scrlView addSubview:appLinktTF];
    
    
    UILabel *  dateHeaderLbl = [[UILabel alloc]initWithFrame:CGRectMake(10, appLinktTF.frame.origin.y+appLinktTF.frame.size.height+5, delegate.windowWidth-100, 30)];
    [dateHeaderLbl setText:[[delegate.languageDict valueForKey:@"when_banner_display"]uppercaseString]];
    [dateHeaderLbl setTextColor:headercolor];
    [dateHeaderLbl setBackgroundColor:clearcolor];
    [dateHeaderLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [dateHeaderLbl setTextAlignment:NSTextAlignmentLeft];
    [scrlView addSubview:dateHeaderLbl];
    
    UILabel *  priceLbl = [[UILabel alloc]initWithFrame:CGRectMake(delegate.windowWidth-210, appLinktTF.frame.origin.y+appLinktTF.frame.size.height+5, 200, 30)];
    [priceLbl setText:[NSString stringWithFormat:@"%@%@ %@",[self.infoDict valueForKey:@"currency_symbol"],[NSString stringWithFormat:@"%@",[self.infoDict valueForKey:@"price_per_day"]],[delegate.languageDict valueForKey:@"per_day"]]];
    [priceLbl setTextColor:redcolor];
    [priceLbl setBackgroundColor:clearcolor];
    [priceLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
    [priceLbl setTextAlignment:NSTextAlignmentRight];
    [scrlView addSubview:priceLbl];
    
    //date picker view
    UIView * datePickerView = [[UIView alloc] initWithFrame:CGRectMake(0, priceLbl.frame.origin.y+priceLbl.frame.size.height+5, delegate.windowWidth, 101)];
    [datePickerView setBackgroundColor:whitecolor];
    
    
    UIButton * dateFromBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [dateFromBtn setFrame:CGRectMake(delegate.windowWidth-30, 15, 20,20)];
    [dateFromBtn setImage:[UIImage imageNamed:@"calender_gray.png"] forState:UIControlStateNormal];
    [dateFromBtn addTarget:self action:@selector(addAppImg:) forControlEvents:UIControlEventTouchUpInside];
    [datePickerView addSubview:dateFromBtn];
    
    UIView *startDatePadding = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 50)];
    startDateTF = [[[UITextField alloc] init] autorelease];
    [startDateTF setFrame:CGRectMake(0,0,delegate.windowWidth,50)];
    [startDateTF setTextColor:Placeholdercolor];
    [startDateTF setPlaceholder:[delegate.languageDict valueForKey:@"start_date"]];
    [startDateTF setTextColor:headercolor];
    [startDateTF setFont:[UIFont fontWithName:appFontRegular size:16]];
    [startDateTF setTextAlignment:NSTextAlignmentLeft];
    [startDateTF setBackgroundColor:clearcolor];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        startDateTF.rightView = startDatePadding;
        startDateTF.rightViewMode = UITextFieldViewModeAlways;
        [dateFromBtn setFrame:CGRectMake(10, 15, 20,20)];
        [startDateTF setTextAlignment:NSTextAlignmentRight];
    }else{
        startDateTF.leftView = startDatePadding;
        startDateTF.leftViewMode = UITextFieldViewModeAlways;
    }
    [startDateTF setDelegate:self];
    startDateTF.inputView = startDatePicker;
    startDateTF.inputAccessoryView = doneToolBar;
    [datePickerView addSubview:startDateTF];
    
    UILabel * separtorLbl = [[UILabel alloc] initWithFrame:CGRectMake(0, 50, delegate.windowWidth, 1)];
    [separtorLbl setBackgroundColor:lineviewColor];
    [datePickerView addSubview:separtorLbl];
    
    
    
    UIButton * dateToBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [dateToBtn setFrame:CGRectMake(delegate.windowWidth-30, 66, 20,20)];
    [dateToBtn setImage:[UIImage imageNamed:@"calender_gray.png"] forState:UIControlStateNormal];
    [datePickerView addSubview:dateToBtn];
    
    UIView * endDatePadding = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 50)];
    endDateTF = [[[UITextField alloc] init] autorelease];
    [endDateTF setFrame:CGRectMake(0,51,delegate.windowWidth-10,50)];
    [endDateTF setTextColor:Placeholdercolor];
    [endDateTF setPlaceholder:[delegate.languageDict valueForKey:@"end_date"]];
    [endDateTF setTextColor:headercolor];
    [endDateTF setFont:[UIFont fontWithName:appFontRegular size:16]];
    [endDateTF setTextAlignment:NSTextAlignmentLeft];
    [endDateTF setBackgroundColor:clearcolor];
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        endDateTF.rightView = endDatePadding;
        endDateTF.rightViewMode = UITextFieldViewModeAlways;
        [endDateTF setTextAlignment:NSTextAlignmentRight];
        [dateToBtn setFrame:CGRectMake(10, 66, 20,20)];
        
    }else{
        endDateTF.leftView = endDatePadding;
        endDateTF.leftViewMode = UITextFieldViewModeAlways;
    }
    endDateTF.inputView = endDatePicker;
    endDateTF.inputAccessoryView = doneToolBar;
    [endDateTF setDelegate:self];
    [datePickerView addSubview:endDateTF];
    
    [scrlView addSubview:datePickerView];
    
    
    //detail label
    detailLbl = [[UILabel alloc]initWithFrame:CGRectMake(10, datePickerView.frame.origin.y+datePickerView.frame.size.height+5, delegate.windowWidth-20, 60)];
    [detailLbl setTextColor:headercolor];
    [detailLbl setBackgroundColor:clearcolor];
    [detailLbl setNumberOfLines:3];
    [detailLbl setFont:[UIFont fontWithName:appFontRegular size:16]];
    [detailLbl setTextAlignment:NSTextAlignmentCenter];
    [scrlView addSubview:detailLbl];
    
    [detailLbl setText:[NSString stringWithFormat:@"%@ 0 days. %@ 0.",[delegate.languageDict valueForKey:@"ads_run"],[delegate.languageDict valueForKey:@"spend"]]];
    NSString * dates = @"0 days.";
    NSString * validity = @"0.";
    
    [detailLbl boldSubstring:dates];
    [detailLbl boldSubstring:validity];
    
    UIView * bottomView = [[UIView alloc] init];
    if (is_iPhoneX) {
        bottomView.frame = CGRectMake(0,delegate.windowHeight-160,delegate.windowWidth,80);
    }else{
        bottomView.frame = CGRectMake(0,delegate.windowHeight-120,delegate.windowWidth,60);
    }
    [bottomView setBackgroundColor:whitecolor];
    //pay now btn
    UIButton * payBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [payBtn setFrame:CGRectMake(10,10,delegate.windowWidth-20,40)];
    payBtn.layer.cornerRadius = 5.0f;
    payBtn.clipsToBounds = true;
    [payBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [payBtn.titleLabel setTextColor:whitecolor];
    [payBtn setBackgroundColor:AppThemeColor];
    [payBtn addTarget:self action:@selector(payBtnTap:) forControlEvents:UIControlEventTouchUpInside];
    [payBtn setTitle:[delegate.languageDict valueForKey:@"pay_now"] forState:UIControlStateNormal];
    [bottomView addSubview:payBtn];
    [self.view addSubview:bottomView];
    
    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
        [appLinktTF setTextAlignment:NSTextAlignmentRight];
        [webLinktTF setTextAlignment:NSTextAlignmentRight];
        [bannerLinkLbl setTextAlignment:NSTextAlignmentRight];
        [dateHeaderLbl setFrame:CGRectMake(delegate.windowWidth-210, appLinktTF.frame.origin.y+appLinktTF.frame.size.height+5, 200, 30)];
        [priceLbl setFrame:CGRectMake(10, appLinktTF.frame.origin.y+appLinktTF.frame.size.height+5, delegate.windowWidth-100, 30)];
        [priceLbl setTextAlignment:NSTextAlignmentLeft];
        [dateHeaderLbl setTextAlignment:NSTextAlignmentRight];
    }
    webCloseBtn.hidden = true;
    appCloseBtn.hidden = true;
    [self loadingIndicator];
    
}

-(void)showDatePicker{
    
    startDatePicker=[[UIDatePicker alloc]init];
    startDatePicker.datePickerMode=UIDatePickerModeDate;
    startDatePicker.minimumDate = [NSDate date];
    [startDatePicker addTarget:self action:@selector(onStartDatePickerValueChanged) forControlEvents:UIControlEventValueChanged];
    
    endDatePicker=[[UIDatePicker alloc]init];
    endDatePicker.datePickerMode=UIDatePickerModeDate;
    endDatePicker.minimumDate = [NSDate date];
    [endDatePicker addTarget:self action:@selector(onEndDatePickerValueChanged) forControlEvents:UIControlEventValueChanged];
    
    doneToolBar = [[UIToolbar alloc]initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 44)];
    doneToolBar.barTintColor = AppThemeColor;
    UIBarButtonItem *doneBtn=[[UIBarButtonItem alloc]initWithTitle:[delegate.languageDict valueForKey:@"Done"] style:UIBarButtonItemStylePlain target:self action:@selector(dismissEditing)];
    [doneBtn setTitleTextAttributes:[NSDictionary dictionaryWithObjectsAndKeys:
                                     [UIFont fontWithName:appFontBold size:17.0], NSFontAttributeName,
                                     whitecolor, NSForegroundColorAttributeName,
                                     nil] forState:UIControlStateNormal];
    UIBarButtonItem *space=[[UIBarButtonItem alloc]initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
    [doneToolBar setItems:[NSArray arrayWithObjects:space,doneBtn, nil]];
}
-(void)dismissEditing{
    [self.view endEditing:YES];
}
- (void)onStartDatePickerValueChanged{
    NSDateFormatter * format = [[NSDateFormatter alloc] init];
    format.dateFormat = @"dd-MMM-yyyy";
    startDateTF.text = [format stringFromDate:startDatePicker.date];
    startDate = [[NSString alloc] initWithFormat: @"%@", [self UTCFormat:startDatePicker.date]];
    endDatePicker.minimumDate = startDatePicker.date;
    endDateTF.text = @"";
    endDate = @"";
    
    
}
- (void)onEndDatePickerValueChanged{
    NSDateFormatter * format = [[NSDateFormatter alloc] init];
    format.dateFormat = @"dd-MMM-yyyy";
    endDateTF.text = [format stringFromDate:endDatePicker.date];
    endDate = [[NSString alloc] initWithFormat: @"%@", [self UTCFormat:endDatePicker.date]];
    [self compareDates];
}

-(void)compareDates{
    NSCalendar *gregorianCalendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    NSLog(@"start date %@ end date %@",startDatePicker.date,endDatePicker.date);
    //    NSDateComponents *components = [gregorianCalendar components:NSCalendarUnitDay
    //                                                        fromDate:startDatePicker.date
    //                                                          toDate:endDatePicker.date
    //                                                         options:0];
    
    
    
    
    NSDate *fromDate;
    NSDate *toDate;
    
    NSCalendar *calendar = [NSCalendar currentCalendar];
    
    [calendar rangeOfUnit:NSCalendarUnitDay startDate:&fromDate
                 interval:NULL forDate:startDatePicker.date];
    [calendar rangeOfUnit:NSCalendarUnitDay startDate:&toDate
                 interval:NULL forDate:endDatePicker.date];
    
    NSDateComponents *difference = [calendar components:NSCalendarUnitDay
                                               fromDate:fromDate toDate:toDate options:0];
    
    
    
    CGFloat price_per_day = [[self.infoDict valueForKey:@"price_per_day"] floatValue];
    NSInteger number_of_day = [difference day]+1;
    CGFloat total_price = number_of_day * price_per_day;
    
    NSString * days = [NSString stringWithFormat:@"%ld days.",(long)number_of_day];
    
    NSLog(@"compare dates %ld",(long)number_of_day);
    NSString * validity = [NSString stringWithFormat:@"%@ %.02f",[self.infoDict valueForKey:@"currency_symbol"],total_price];
    totalamount = [NSString stringWithFormat: @"%f",total_price];
    
    [detailLbl setText:[NSString stringWithFormat:@"%@ %@ %@ %@",[delegate.languageDict valueForKey:@"ads_run"],days,[delegate.languageDict valueForKey:@"spend"],validity]];
    [detailLbl boldSubstring:days];
    [detailLbl boldSubstring:validity];
    
    
    
    
}
#pragma banner page
-(void) addAppImg:(id)sender{
    pickFor = @"app";
    [self showMenu];
    
}
#pragma banner page
-(void) addWebImg:(id)sender{
    pickFor = @"web";
    [self showMenu];
}

#pragma pay btn tapped
-(void)payBtnTap:(id)sender{
    if (!webImgUploaded) {
        [self showMsg:[delegate.languageDict valueForKey:@"upload_web"]];
    }else if(!appImgUploaded){
        [self showMsg:[delegate.languageDict valueForKey:@"upload_app"]];
    }else if([webLinktTF.text isEqualToString:@""]){
        [self showMsg:[delegate.languageDict valueForKey:@"enter_weblink"]];
    }else if(![HSUtility validateUrl:webLinktTF.text]){
        [self showMsg:[delegate.languageDict valueForKey:@"enter_valid_weblink"]];
    }else if([appLinktTF.text isEqualToString:@""]){
        [self showMsg:[delegate.languageDict valueForKey:@"enter_applink"]];
    }else if(![HSUtility validateUrl:appLinktTF.text]){
        [self showMsg:[delegate.languageDict valueForKey:@"enter_valid_applink"]];
    }else if([startDateTF.text isEqualToString:@""]){
        [self showMsg:[delegate.languageDict valueForKey:@"choose_start_date"]];
    }else if([endDateTF.text isEqualToString:@""]){
        [self showMsg:[delegate.languageDict valueForKey:@"choose_end_date"]];
    }else{
        [self checkAvailablity];
    }
}

-(void)paymentProcess{
    [self stopLoading];
    
    [self addBannerService];
    
    
    
//    BTDropInRequest *request = [[BTDropInRequest alloc] init];
//
//    dispatch_async(dispatch_get_main_queue(), ^{
//        BTDropInController *dropIn = [[BTDropInController alloc] initWithAuthorization:self.braintreeClient request:request handler:^(BTDropInController * _Nonnull controller, BTDropInResult * _Nullable result, NSError * _Nullable error)
//                                      {
//
//
//                                          if (error != nil) {
//                                              [self stopLoading];
//                                          }
//                                          else if (result.cancelled)
//                                          {
//
//                                              [self stopLoading];
//                                              [self dismissViewControllerAnimated:YES completion:nil];
//                                          } else
//                                          {
//
//                                              [self dismissViewControllerAnimated:YES completion:nil];
//                                              [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
//                                              [self addBannerService:result.paymentMethod.nonce];
//
//                                          }
//                                      }];
//        [self presentViewController:dropIn animated:YES completion:nil];
//    });
    
}

-(void)deleteAppImg:(id)sender{
    [appBtn setImage:[UIImage imageNamed:@"plus_sign.png"] forState:UIControlStateNormal];
    appImgView.image = nil;
    appImgUploaded = FALSE;
    appCloseBtn.hidden = true;
}
-(void)deleteWebImg:(id)sender{
    webImgView.image = nil;
    webImgUploaded = FALSE;
    [webBtn setImage:[UIImage imageNamed:@"plus_sign.png"] forState:UIControlStateNormal];
    webCloseBtn.hidden = true;
}

-(void)showMenu{
    
    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        
        // Cancel button tappped.
        [self dismissViewControllerAnimated:YES completion:nil];
    }]];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"gallery"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        [self dismissViewControllerAnimated:YES completion:nil];
        [self pickPhoto];
    }]];
    
    // Present action sheet.
    [self presentViewController:actionSheet animated:YES completion:nil];
    
}
//-(void)openCamera{
//    UIImagePickerController *picker = [[UIImagePickerController alloc] init];
//    picker.delegate = self;
//    picker.sourceType = UIImagePickerControllerSourceTypeCamera;
//    picker.cameraDevice = UIImagePickerControllerCameraDeviceFront;
//    picker.showsCameraControls = YES;
//    [self presentViewController:picker animated:YES completion:nil];
//}
-(void) pickPhoto
{
    UIImagePickerController *picker ;
    picker = [[UIImagePickerController alloc] init];
    picker.delegate = self;
    
    if([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary])
    {
        picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    }
    else
    {
        picker.sourceType = UIImagePickerControllerSourceTypeSavedPhotosAlbum;
    }
    picker.modalPresentationStyle = UIModalPresentationFullScreen;
    [self presentViewController:picker animated:YES completion:nil];
}

-(void) imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary *)info{
    UIImage *image;
    image=(UIImage *)[info valueForKey:UIImagePickerControllerOriginalImage];
    
    CGFloat widthInPixel = image.size.width * image.scale;
    CGFloat heightInPixel = image.size.height * image.scale;
    
    NSLog(@"HEIGHT %f WIDTH %f",heightInPixel,widthInPixel);
    
    if ([pickFor isEqualToString:@"app"]) {
        if (heightInPixel == 500 && widthInPixel == 1024){
            appInfoLbl.textColor = headercolor;
            appImgUploaded = TRUE;
            appImgView.image = image;
            [appBtn setImage:nil forState:UIControlStateNormal];
            appCloseBtn.hidden = false;
            [self uploadBanner:image];
        }else{
            appInfoLbl.textColor = redcolor;
            [self showMsg:[NSString stringWithFormat:@"%@ 1024px X 500px",[delegate.languageDict valueForKey:@"image_size_alert"]]];
        }
    }else if ([pickFor isEqualToString:@"web"]){
        
        if (heightInPixel == 400 && widthInPixel == 1920){
            webInfoLbl.textColor = headercolor;
            webImgUploaded = TRUE;
            webImgView.image = image;
            [webBtn setImage:nil forState:UIControlStateNormal];
            webCloseBtn.hidden = false;
            [self uploadWebBanner:image];
        }else{
            webInfoLbl.textColor = redcolor;
            [self showMsg:[NSString stringWithFormat:@"%@ 1920px X 400px",[delegate.languageDict valueForKey:@"image_size_alert"]]];
            
        }
    }
    [self dismissViewControllerAnimated:YES completion:nil];
}
- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker
{
    [self dismissViewControllerAnimated:YES completion:nil];
}

//upload banner
-(void)uploadBanner:(UIImage *)img{
    NSMutableDictionary* _params = [[NSMutableDictionary alloc] init];
    [_params setObject:pickFor forKey:@"type"];
    
    NSLog(@"UPLOAD BANNER PARAMS %@",_params);
    
    // the boundary string : a random string, that will not repeat in post data, to separate post data fields.
    NSString *BoundaryConstant = @"----------V2ymHFg03ehbqgZCaKO6jy";
    
    // string constant for the post parameter 'file'. My server uses this name: `file`. Your's may differ
    NSString* FileParamConstant = @"images";
    
    // the server url to which the image (or the media) is uploaded. Use your server url here
    NSURL* requestURL = [NSURL URLWithString:uploadImageURL];
    
    // create request
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] init];
    [request setCachePolicy:NSURLRequestReloadIgnoringLocalCacheData];
    [request setHTTPShouldHandleCookies:NO];
    [request setTimeoutInterval:30];
    [request setHTTPMethod:@"POST"];
    
    // set Content-Type in HTTP header
    NSString *contentType = [NSString stringWithFormat:@"multipart/form-data; boundary=%@", BoundaryConstant];
    [request setValue:contentType forHTTPHeaderField: @"Content-Type"];
    
    // post body
    NSMutableData *body = [NSMutableData data];
    
    // add params (all params are strings)
    for (NSString *param in _params) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"\r\n\r\n", param] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"%@\r\n", [_params objectForKey:param]] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    // add image data
    NSData *imageData = UIImageJPEGRepresentation(img, 1.0);
    if (imageData) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"; filename=\"image.jpg\"\r\n", FileParamConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[@"Content-Type: image/jpeg\r\n\r\n" dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:imageData];
        [body appendData:[[NSString stringWithFormat:@"\r\n"] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    [body appendData:[[NSString stringWithFormat:@"--%@--\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
    
    // setting the body of the post to the reqeust
    [request setHTTPBody:body];
    
    // set the content-length
    NSString *postLength = [NSString stringWithFormat:@"%lu", (unsigned long)[body length]];
    [request setValue:postLength forHTTPHeaderField:@"Content-Length"];
    
    // set URL
    [request setURL:requestURL];
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error)
                                      {
                                          if(data!=nil){
                                              NSError *parseError = nil;
                                              NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                                              NSLog(@"UPLOADED %@",responseDictionary);
                                              if ([[responseDictionary valueForKey:@"status"] isEqualToString:@"true"]) {
                                                  NSLog(@"app banner type");
                                                  NSLog(@"app banner entered");
                                                  
                                                  self.appBannerName = [[NSString alloc] initWithFormat:@"%@",[responseDictionary valueForKeyPath:@"banner.app_banner_url"]];
                                                  [[NSUserDefaults standardUserDefaults] setObject: _appBannerName forKey:@"bennername"];
                                                  NSLog(@"app banner link %@",self.appBannerName);
                                              }
                                          }
                                      }];
    [dataTask resume];
    
}

//upload banner
-(void)uploadWebBanner:(UIImage *)img{
    NSMutableDictionary* _params = [[NSMutableDictionary alloc] init];
    [_params setObject:pickFor forKey:@"type"];
    
    NSLog(@"UPLOAD BANNER PARAMS %@",_params);
    
    // the boundary string : a random string, that will not repeat in post data, to separate post data fields.
    NSString *BoundaryConstant = @"----------V2ymHFg03ehbqgZCaKO6jy";
    
    // string constant for the post parameter 'file'. My server uses this name: `file`. Your's may differ
    NSString* FileParamConstant = @"images";
    
    // the server url to which the image (or the media) is uploaded. Use your server url here
    NSURL* requestURL = [NSURL URLWithString:uploadImageURL];
    
    // create request
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] init];
    [request setCachePolicy:NSURLRequestReloadIgnoringLocalCacheData];
    [request setHTTPShouldHandleCookies:NO];
    [request setTimeoutInterval:30];
    [request setHTTPMethod:@"POST"];
    
    // set Content-Type in HTTP header
    NSString *contentType = [NSString stringWithFormat:@"multipart/form-data; boundary=%@", BoundaryConstant];
    [request setValue:contentType forHTTPHeaderField: @"Content-Type"];
    
    // post body
    NSMutableData *body = [NSMutableData data];
    
    // add params (all params are strings)
    for (NSString *param in _params) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"\r\n\r\n", param] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"%@\r\n", [_params objectForKey:param]] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    // add image data
    NSData *imageData = UIImageJPEGRepresentation(img, 1.0);
    if (imageData) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"; filename=\"image.jpg\"\r\n", FileParamConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[@"Content-Type: image/jpeg\r\n\r\n" dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:imageData];
        [body appendData:[[NSString stringWithFormat:@"\r\n"] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    [body appendData:[[NSString stringWithFormat:@"--%@--\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
    
    // setting the body of the post to the reqeust
    [request setHTTPBody:body];
    
    // set the content-length
    NSString *postLength = [NSString stringWithFormat:@"%lu", (unsigned long)[body length]];
    [request setValue:postLength forHTTPHeaderField:@"Content-Length"];
    
    // set URL
    [request setURL:requestURL];
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error)
                                      {
                                          if(data!=nil){
                                              NSError *parseError = nil;
                                              NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                                              NSLog(@"UPLOADED %@",responseDictionary);
                                              if ([[responseDictionary valueForKey:@"status"] isEqualToString:@"true"]) {
                                                  NSLog(@"web banner type");
                                                  self.webBannerName = [[NSString alloc] initWithFormat:@"%@",[responseDictionary valueForKeyPath:@"banner.web_banner_url"]];
                                                  NSLog(@"web banner link %@",self.webBannerName);
                                              }
                                          }
                                      }];
    [dataTask resume];
    
}
//-(BOOL) textFieldShouldBeginEditing:(UITextField*)textField{
//    if (textField == startDateTF) {
//        dateFrom = @"start";
//    }else if (textField == endDateTF){
//        dateFrom = @"end";
//    }
//    CGRect textFieldRect = [self.view.window convertRect:textField.bounds fromView:textField];
//    CGRect viewRect = [self.view.window convertRect:self.view.bounds fromView:self.view];
//    CGFloat midline = textFieldRect.origin.y + 0.5 * textFieldRect.size.height;
//    CGFloat numerator =  midline - viewRect.origin.y  - MINIMUM_SCROLL_FRACTION * viewRect.size.height;
//    CGFloat denominator = (MAXIMUM_SCROLL_FRACTION - MINIMUM_SCROLL_FRACTION)
//    * viewRect.size.height;
//    CGFloat heightFraction = numerator / denominator;
//    if (heightFraction < 0.0)
//    {
//        heightFraction = 0.0;
//    }
//    else if (heightFraction > 1.0)
//    {
//        heightFraction = 1.0;
//    }
//    UIInterfaceOrientation orientation = [[UIApplication sharedApplication] statusBarOrientation];
//    if (orientation == UIInterfaceOrientationPortrait ||
//        orientation == UIInterfaceOrientationPortraitUpsideDown)
//    {
//        animatedDistance = floor(PORTRAIT_KEYBOARD_HEIGHT * heightFraction);
//    }
//    else
//    {
//        animatedDistance = floor(LANDSCAPE_KEYBOARD_HEIGHT * heightFraction);
//    }
//    CGRect viewFrame = self.view.frame;
//    viewFrame.origin.y -= animatedDistance;
//
//    [UIView beginAnimations:nil context:NULL];
//    [UIView setAnimationBeginsFromCurrentState:YES];
//    [UIView setAnimationDuration:KEYBOARD_ANIMATION_DURATION];
//    [scrlView setFrame:viewFrame];
//    [UIView commitAnimations];
//
//    return YES;
//}
- (void)textFieldDidBeginEditing:(UITextField *)textField {
    if (textField == startDateTF) {
        dateFrom = @"start";
        
    }else if (textField == endDateTF){
        dateFrom = @"end";
    }
    CGRect textFieldRect = [self.view.window convertRect:textField.bounds fromView:textField];
    CGRect viewRect = [self.view.window convertRect:self.view.bounds fromView:self.view];
    CGFloat midline = textFieldRect.origin.y + 0.5 * textFieldRect.size.height;
    CGFloat numerator =  midline - viewRect.origin.y  - MINIMUM_SCROLL_FRACTION * viewRect.size.height;
    CGFloat denominator = (MAXIMUM_SCROLL_FRACTION - MINIMUM_SCROLL_FRACTION)
    * viewRect.size.height;
    CGFloat heightFraction = numerator / denominator;
    if (heightFraction < 0.0)
    {
        heightFraction = 0.0;
    }
    else if (heightFraction > 1.0)
    {
        heightFraction = 1.0;
    }
    UIInterfaceOrientation orientation = [[UIApplication sharedApplication] statusBarOrientation];
    if (orientation == UIInterfaceOrientationPortrait ||
        orientation == UIInterfaceOrientationPortraitUpsideDown)
    {
        animatedDistance = floor(PORTRAIT_KEYBOARD_HEIGHT * heightFraction);
    }
    else
    {
        animatedDistance = floor(LANDSCAPE_KEYBOARD_HEIGHT * heightFraction);
    }
    CGRect viewFrame = self.view.frame;
    viewFrame.origin.y -= animatedDistance;
    
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationBeginsFromCurrentState:YES];
    [UIView setAnimationDuration:KEYBOARD_ANIMATION_DURATION];
    dispatch_time_t deferTime = 2.0f;
    dispatch_after(deferTime, dispatch_get_main_queue(), ^{
        [scrlView setFrame:viewFrame];
    });
    
    [UIView commitAnimations];
    
}
- (BOOL) textFieldShouldEndEditing:(UITextField*)textField
{
    [textField resignFirstResponder];
    [scrlView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    return YES;
}

//check availablity
-(void)checkAvailablity{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@banneravailability",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&start_date=%@&end_date=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],startDate,endDate];
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    NSError *parseError = nil;
                    
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    NSLog(@"RESPONSE %@ ",responseDictionary);
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {
                        [self paymentProcess];
                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }else{
                        [self showMsg:[responseDictionary valueForKey:@"message"]];
                    }
                }
                
            }];
            [dataTask resume];
        });
    }
}

-(void)showMsg:(NSString *)msg{
    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:msg preferredStyle:UIAlertControllerStyleAlert];
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
    }]];
    
    // Present action sheet.
    [self presentViewController:actionSheet animated:YES completion:nil];
}
-(void)addBannerService{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }
    else
    {
        dispatch_async(dispatch_get_main_queue(), ^{
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@addbannerkevinpayment",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&currency_code=%@&price=%@&app_banner_url=%@&web_banner_url=%@&app_banner_link=%@&web_banner_link=%@&start_date=%@&end_date=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[self.infoDict valueForKey:@"currency_code"],totalamount,self.appBannerName,self.webBannerName,appLinktTF.text,webLinktTF.text,startDate,endDate];
            
            [[NSUserDefaults standardUserDefaults] setObject: [self.infoDict valueForKey:@"currency_code"]  forKey:@"currencycode"];
            [[NSUserDefaults standardUserDefaults] setObject: totalamount forKey:@"priceday"];
            [[NSUserDefaults standardUserDefaults] setObject: _webBannerName forKey:@"webbenner"];
            [[NSUserDefaults standardUserDefaults] setObject: appLinktTF.text forKey:@"applink"];
            [[NSUserDefaults standardUserDefaults] setObject: webLinktTF.text forKey:@"weblink"];
            [[NSUserDefaults standardUserDefaults] setObject: startDate forKey:@"start"];
            [[NSUserDefaults standardUserDefaults] setObject: endDate forKey:@"end"];
           
            NSLog(@"REQUEST %@ ",userUpdate);
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    dispatch_async(dispatch_get_main_queue(), ^{
                    NSError *parseError = nil;
                    NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                    NSLog(@"RESPONSE %@ ",responseDictionary);
                    if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                    {

                        dispatch_async(dispatch_get_main_queue(), ^{
                            [self performSelectorInBackground:@selector(stopLoading) withObject:nil];
                            [self stopLoading];
                        ThawaniPaymentPage *paymentViewController = [[ThawaniPaymentPage alloc] initWithNibName:@"ThawaniPaymentPage" bundle:nil];
                        
                            paymentViewController.urlContent = [responseDictionary objectForKey:@"url"];
                             
                            [self.navigationController pushViewController:paymentViewController animated:false];
            
                       });
                        
                    }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                        [HSUtility adminDisable];
                    }
                    else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"false"]){
                        UIAlertController *alert = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"alert"] message:[NSString stringWithFormat:@"Something went Wrong"] preferredStyle:UIAlertControllerStyleAlert];
                        
                        UIAlertAction *ok = [UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action){
                                                 //BUTTON OK CLICK EVENT
                                                 [delegate.window.rootViewController dismissViewControllerAnimated:true completion:nil];
                                                
                                             }];
                        [alert addAction:ok];
                        [delegate.window.rootViewController presentViewController:alert animated:YES completion:nil];
                    }

                    //                    [self stopLoading];
                    });
                    }
                
            }];
            [dataTask resume];
        });
    }
}

-(void)getBraintreeToken{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@braintreeClientToken",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate = [NSString stringWithFormat:@"%@&currency_code=%@",restAuth,[self.infoDict valueForKey:@"currency_code"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            NSLog(@"BRAINTREE TOKEN %@",responseDictionary);
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    self.braintreeClient = [[NSString alloc] initWithFormat:@"%@",[responseDictionary objectForKey:@"token"]];
                });
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

-(NSString *)UTCFormat:(NSDate *)date
{
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    NSTimeZone *timeZone = [NSTimeZone timeZoneWithName:@"UTC"];
    [dateFormatter setTimeZone:timeZone];
    [dateFormatter setDateFormat:@"yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"];
    NSString *dateString = [dateFormatter stringFromDate:date];
    
    return dateString;
}
#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
    [self.view bringSubviewToFront:_multiColorLoader];
}

-(void) startLoading
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
        [_multiColorLoader setHidden:NO];
        [_multiColorLoader startAnimation];
    });
}

-(void) stopLoading
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
        [_multiColorLoader setHidden:YES];
        [_multiColorLoader stopAnimation];
    });
}


@end
