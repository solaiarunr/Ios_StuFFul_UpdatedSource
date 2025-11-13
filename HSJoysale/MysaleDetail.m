//
//  MysaleDetail.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 21/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//



#import "MysaleDetail.h"
#import "shippingDetail.h"
#import "EditTrackDetail.h"
#import "MessageDetailPage.h"
#import "PaymentInfoPage.h"

@interface MysaleDetail ()
#define opwhitecolor [UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:0.9]
@end

@implementation MysaleDetail

- (void)viewDidLoad {
    
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    printview = [[UIView alloc] init];
    [self printView];
    //Appearance
    delegate.BankFlag = NO;

    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];
    [self.view setBackgroundColor:BackGroundColor];
    [MainView setBackgroundColor:BackGroundColor];
    //Properties
    
//    UILabel *viewlabel = [[UILabel alloc] init];
//    [viewlabel setFrame:CGRectMake(0, 0,delegate.windowWidth, 1)];
//    [viewlabel setBackgroundColor:BackGroundColor];
//    [footerView addSubview:viewlabel];
    
    
    statusBarView = [UIView new];
    [statusBarView setFrame:CGRectMake(0, -64, delegate.windowWidth, 20)];
    
    if(is_iPhoneX)
    {
        [statusBarView setFrame:CGRectMake(0, -145, delegate.windowWidth, 44)];
        [orderDetailTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, MainView.frame.size.height-80)];

    }
    [statusBarView setBackgroundColor:AppThemeColor];
    [self.view addSubview:statusBarView];

    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    [orderDetailTableview reloadData];
    [orderDetailTableview setBackgroundColor:BackGroundColor];
    [backBtn setEnabled:YES];
    [chatsellerBtn.titleLabel setFont:ButtonFont];
    [chatsellerBtn.layer setCornerRadius:3];
    [chatsellerBtn.layer setMasksToBounds:YES];
    [chatsellerBtn setTitle:[delegate.languageDict objectForKey:@"chatwithbuyer"] forState:UIControlStateNormal];
    [chatsellerBtn setBackgroundColor:AppThemeColor];

    if (is_iPhoneX) {
        footerView.frame = CGRectMake(0, delegate.windowHeight-160, delegate.windowWidth, 80);
        
        chatsellerBtn.frame = CGRectMake(10, 10, delegate.windowWidth-20, 40);
        [MainView addSubview:footerView];
    }
    status = @"";
    shippedFlag = NO;

    //Fuction call
    [self barButtonFunction];
    [self loadingIndicator];
    [self loadUserProfile];
    [super viewDidLoad];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}
-(void) viewWillAppear:(BOOL)animated
{
    [self setNeedsStatusBarAppearanceUpdate];
    
    //add
     
    if(delegate.BankFlag){
        delegate.BankFlag = NO;
        status = @"processing";
        _bankcheck = @"Account added";
         [self orderstatus:apiusername api_password:apipassword orderid:[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"] chstatus:@"processing" subject:@"" message:@"" id:@"" shippingdate:@"" couriername:@"" courierservice:@"" trackid:@"" notes:@""];
    }
         
     


    //Appearance
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];
    [MainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];

    if(shippedFlag){
        shippedFlag=NO;
        NSLog(@"orderDetailArray bef:%@",orderDetailArray);
        NSLog(@"delegate.mysaleParticularArray bef:%@",delegate.mysaleParticularArray);
        [orderDetailArray replaceObjectAtIndex:0 withObject:[delegate.mysaleParticularArray objectAtIndex:0]];
        NSLog(@"orderDetailArray:%@",orderDetailArray);

    }
    [self loadUserProfile];
    [orderDetailTableview reloadData];
    [backBtn setEnabled:YES];
    if(delegate.BankFlag == TRUE) {
        
        
    }
}

#pragma mark - Navigation Items

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:whitecolor];
    
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -10;
    }
    backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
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
    
//    UIImageView * orderImg = [[[UIImageView alloc] init] autorelease];
//    [orderImg setBackgroundColor:clearcolor];
//    [orderImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"buyer_img"]]]];
//
//    [orderImg setFrame:CGRectMake(45+[HSUtility adjustablePadding], 0, 40, 40)];
//    [orderImg setContentMode:UIViewContentModeScaleAspectFill];
//    orderImg.layer.masksToBounds=YES;
//    orderImg.layer.cornerRadius=20;
//    [leftNaviNaviButtonView addSubview:orderImg];
    
    
    UIImageView * orderImg = [[[UIImageView alloc] init] autorelease];
    [orderImg setBackgroundColor:clearcolor];
    [orderImg sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"buyer_img"]]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    [orderImg setFrame:CGRectMake(45+[HSUtility adjustablePadding], 0, 40, 40)];
    [orderImg setContentMode:UIViewContentModeScaleAspectFill];
    orderImg.layer.masksToBounds=YES;
    orderImg.layer.cornerRadius=20;
    [leftNaviNaviButtonView addSubview:orderImg];
    
    
    UILabel * itemnamelbl = [[[UILabel alloc]init]autorelease];
    [itemnamelbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"buyer_name"]];
    [itemnamelbl setTextColor:BlackTextColor];
    [itemnamelbl setBackgroundColor:clearcolor];
    [itemnamelbl setFont:[UIFont fontWithName:appFontRegular size:20]];
    [itemnamelbl setFrame:CGRectMake(95+[HSUtility adjustablePadding],5,delegate.windowWidth-200,34)];
    [itemnamelbl setTextAlignment:NSTextAlignmentLeft];
    [leftNaviNaviButtonView addSubview:itemnamelbl];
    
    UIButton * moreBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [moreBtn setFrame:CGRectMake(delegate.windowWidth-41+[HSUtility adjustablePadding],13,30,20)];
    [moreBtn addTarget:self action:@selector(MoreBtnPopupNew:) forControlEvents:UIControlEventTouchUpInside];
    [moreBtn setImage:[UIImage imageNamed:@"option_black.png"] forState:UIControlStateNormal];
    [moreBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    UIButton * printBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [printBtn setBackgroundColor:clearcolor];
    [printBtn setTag:1000];
    [printBtn setFrame:CGRectMake(delegate.windowWidth-70+[HSUtility adjustablePadding],13,25,20)];
    //    printBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [printBtn setImage:[UIImage imageNamed:@"black_print.png"] forState:UIControlStateNormal];
    [printBtn setImage:[UIImage imageNamed:@"black_print.png"] forState:UIControlStateHighlighted];
    [printBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [printBtn addTarget:self action:@selector(searchPageTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:printBtn];

    if(![[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"cancelled"]){
        [leftNaviNaviButtonView addSubview:moreBtn];
    }


    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}
//add

-(void) redirecttoCheckout:(NSString*)frompage {
    pagefrom=frompage;
}

-(void) printView{
    [printview setBackgroundColor:clearcolor];
    [printview setFrame:CGRectMake(0, 0, 595, 842)];
    
    double unixTimeStamp1 = [[[orderDetailArray objectAtIndex:0] objectForKey:@"saledate"] doubleValue];
    NSTimeInterval _interval=unixTimeStamp1;
    NSDate *date1 = [NSDate dateWithTimeIntervalSince1970:_interval];
    NSDateFormatter *_formatter=[[NSDateFormatter alloc]init];
    [_formatter setLocale:[NSLocale currentLocale]];
    [_formatter setDateFormat:@"MMM dd yyyy"];
    NSString *_date=[_formatter stringFromDate:date1];

    UILabel * invoicelbl = [[[UILabel alloc] init] autorelease];
    [invoicelbl setText:[NSString stringWithFormat:@"Order # %@ on %@",[[orderDetailArray objectAtIndex:0] objectForKey:@"invoice"],_date]];
    [invoicelbl setFont:[UIFont fontWithName:appFontBold size:delegate.titleSize]];
    [invoicelbl setTextColor:headercolor];
    [invoicelbl setFrame:CGRectMake(10, 0, printview.frame.size.width, 100)];
    [printview addSubview:invoicelbl];
    
    UILabel * paymethod = [[[UILabel alloc] init] autorelease];
    [paymethod setText:[NSString stringWithFormat:@"Payment method : %@",[[orderDetailArray objectAtIndex:0] objectForKey:@"payment_type"]]];
    [paymethod setFont:[UIFont fontWithName:appFontRegular size:delegate.titleSize]];
    [paymethod setTextColor:headercolor];
    [paymethod setFrame:CGRectMake(10, 100, printview.frame.size.width, 50)];
    [printview addSubview:paymethod];
    
    UILabel * paystatus = [[[UILabel alloc] init] autorelease];
    [paystatus setText:[NSString stringWithFormat:@"Payment status : Completed"]];
    [paystatus setFont:[UIFont fontWithName:appFontRegular size:delegate.titleSize]];
    [paystatus setTextColor:headercolor];
    [paystatus setFrame:CGRectMake(10, 150, printview.frame.size.width, 50)];
    [printview addSubview:paystatus];

    UIView * detailsView = [[[UIView alloc] init] autorelease];
    [detailsView setFrame:CGRectMake(-3, 200, printview.frame.size.width+7, 300)];
    [detailsView.layer setBorderColor:BackGroundColor.CGColor];
    [detailsView.layer setBorderWidth:2];
    [printview addSubview:detailsView];

    UILabel * buyerdet = [[[UILabel alloc] init] autorelease];
    [buyerdet setText:@"Buyer Detail"];
    [buyerdet setFont:[UIFont fontWithName:appFontBold size:delegate.titleSize]];
    [buyerdet setTextColor:headercolor];
    [buyerdet setFrame:CGRectMake(10, 0, (detailsView.frame.size.width/2)-10, 50)];
    [detailsView addSubview:buyerdet];
    
    UILabel * buyername = [[[UILabel alloc] init] autorelease];
    [buyername setText:[NSString stringWithFormat:@"Name %@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"buyer_name"]]];
    buyername.backgroundColor = clearcolor;
    [buyername setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
    buyername.lineBreakMode = NSLineBreakByWordWrapping;
    buyername.numberOfLines = 0;
    [buyername setTextColor:headercolor];
    [detailsView addSubview:buyername];
    [buyername setFrame:CGRectMake(10, 50, (detailsView.frame.size.width/2)-10, 25)];

    UILabel * buyeremail = [[[UILabel alloc] init] autorelease];
    [buyeremail setText:[NSString stringWithFormat:@"Email %@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"buyer_email"]]];
    buyeremail.backgroundColor = clearcolor;
    [buyeremail setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    buyeremail.lineBreakMode = NSLineBreakByWordWrapping;
    buyeremail.numberOfLines = 0;
    [buyeremail setTextColor:headercolor];
    [detailsView addSubview:buyeremail];
    [buyeremail setFrame:CGRectMake(10, 75, (detailsView.frame.size.width/2)-10, 25)];

    UILabel * shippingdet = [[[UILabel alloc] init] autorelease];
    [shippingdet setText:@"Shipping Detail"];
    [shippingdet setFont:[UIFont fontWithName:appFontBold size:delegate.titleSize]];
    [shippingdet setTextColor:headercolor];
    [shippingdet setFrame:CGRectMake((detailsView.frame.size.width/2), 0, (detailsView.frame.size.width/2)-10, 50)];
    [detailsView addSubview:shippingdet];
    
    UILabel * nicknameLbl = [[[UILabel alloc]init]autorelease];
    nicknameLbl.backgroundColor = clearcolor;
    [nicknameLbl setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
    nicknameLbl.lineBreakMode = NSLineBreakByWordWrapping;
    nicknameLbl.numberOfLines = 0;
    [nicknameLbl setTextColor:headercolor];
    [detailsView addSubview:nicknameLbl];
    
    UILabel * fullnameLbl = [[[UILabel alloc]init]autorelease];
    fullnameLbl.backgroundColor = clearcolor;
    [fullnameLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    fullnameLbl.lineBreakMode = NSLineBreakByWordWrapping;
    fullnameLbl.numberOfLines = 0;
    [fullnameLbl setTextColor:headercolor];
    [detailsView addSubview:fullnameLbl];
    
    UILabel * address1Lbl = [[[UILabel alloc]init]autorelease];
    address1Lbl.backgroundColor = clearcolor;
    [address1Lbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    address1Lbl.lineBreakMode = NSLineBreakByWordWrapping;
    address1Lbl.numberOfLines = 0;
    [address1Lbl setTextColor:headercolor];
    [detailsView addSubview:address1Lbl];
    
    UILabel * address2Lbl = [[[UILabel alloc]init]autorelease];
    address2Lbl.backgroundColor = clearcolor;
    [address2Lbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    address2Lbl.lineBreakMode = NSLineBreakByWordWrapping;
    address2Lbl.numberOfLines = 0;
    [address2Lbl setTextColor:headercolor];
    [detailsView addSubview:address2Lbl];
    
    UILabel * cityLbl = [[[UILabel alloc]init]autorelease];
    cityLbl.backgroundColor = clearcolor;
    [cityLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    cityLbl.lineBreakMode = NSLineBreakByWordWrapping;
    cityLbl.numberOfLines = 0;
    [cityLbl setTextColor:headercolor];
    [detailsView addSubview:cityLbl];
    
    UILabel * stateLbl = [[[UILabel alloc]init]autorelease];
    stateLbl.backgroundColor = clearcolor;
    [stateLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    stateLbl.lineBreakMode = NSLineBreakByWordWrapping;
    stateLbl.numberOfLines = 0;
    [stateLbl setTextColor:headercolor];
    [detailsView addSubview:stateLbl];
    
    UILabel * countryLbl = [[[UILabel alloc]init]autorelease];
    countryLbl.backgroundColor = clearcolor;
    [countryLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    countryLbl.lineBreakMode = NSLineBreakByWordWrapping;
    countryLbl.numberOfLines = 0;
    [countryLbl setTextColor:headercolor];
    [detailsView addSubview:countryLbl];
    
    UILabel * phonenoLbl = [[[UILabel alloc]init]autorelease];
    phonenoLbl.backgroundColor = clearcolor;
    [phonenoLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    phonenoLbl.lineBreakMode = NSLineBreakByWordWrapping;
    phonenoLbl.numberOfLines = 0;
    [phonenoLbl setTextColor:headercolor];
    [detailsView addSubview:phonenoLbl];
    
    
    [nicknameLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"nickname"]];
    [fullnameLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"name"]];
    [address1Lbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"address1"]];
    [address2Lbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"address2"]];
    [cityLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"city"]];
    [stateLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"state"]];
    [countryLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"country"]];
    [phonenoLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"phone"]];
    
    CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:nicknameLbl.text font:[UIFont fontWithName:appFontBold size:delegate.normalText] lableWidth:(detailsView.frame.size.width/2)-10 lableHeight:FLT_MAX];
    CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:fullnameLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:(detailsView.frame.size.width/2)-10 lableHeight:FLT_MAX];
    CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:address1Lbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:(detailsView.frame.size.width/2)-10 lableHeight:FLT_MAX];
    CGSize address2LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize: address2Lbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:(detailsView.frame.size.width/2)-10 lableHeight:FLT_MAX];
    CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:cityLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:(detailsView.frame.size.width/2)-10 lableHeight:FLT_MAX];
    CGSize stateLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:stateLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:(detailsView.frame.size.width/2)-10 lableHeight:FLT_MAX];
    CGSize countryLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:countryLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:(detailsView.frame.size.width/2)-10 lableHeight:FLT_MAX];
    CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:phonenoLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:(detailsView.frame.size.width/2)-10 lableHeight:FLT_MAX];
    
    [nicknameLbl setFrame:CGRectMake((detailsView.frame.size.width/2),50,(detailsView.frame.size.width/2)-10,nicknameLblSuggestedSize.height+5)];
    [fullnameLbl setFrame:CGRectMake((detailsView.frame.size.width/2),nicknameLbl.frame.origin.y+nicknameLbl.frame.size.height+2,(detailsView.frame.size.width/2)-10,fullnameLblSuggestedSize.height+5)];
    [address1Lbl setFrame:CGRectMake((detailsView.frame.size.width/2),fullnameLbl.frame.origin.y+fullnameLbl.frame.size.height+2,(detailsView.frame.size.width/2)-10,address1LblSuggestedSize.height+5)];
    if(address2Lbl.text.length!=0){
        [address2Lbl setFrame:CGRectMake((detailsView.frame.size.width/2),address1Lbl.frame.origin.y+address1Lbl.frame.size.height+2,(detailsView.frame.size.width/2)-10,address2LblSuggestedSize.height+5)];
    }else{
        [address2Lbl setFrame:CGRectMake((detailsView.frame.size.width/2),address1Lbl.frame.origin.y+address1Lbl.frame.size.height+2,(detailsView.frame.size.width/2)-10,0)];
    }
    [cityLbl setFrame:CGRectMake((detailsView.frame.size.width/2),address2Lbl.frame.origin.y+address2Lbl.frame.size.height+2,(detailsView.frame.size.width/2)-10,cityLblSuggestedSize.height+5)];
    [stateLbl setFrame:CGRectMake((detailsView.frame.size.width/2),cityLbl.frame.origin.y+cityLbl.frame.size.height+2,(detailsView.frame.size.width/2)-10,stateLblSuggestedSize.height+5)];
    [countryLbl setFrame:CGRectMake((detailsView.frame.size.width/2),stateLbl.frame.origin.y+stateLbl.frame.size.height+2,(detailsView.frame.size.width/2)-10,countryLblSuggestedSize.height+5)];
    [phonenoLbl setFrame:CGRectMake((detailsView.frame.size.width/2),countryLbl.frame.origin.y+countryLbl.frame.size.height+2,(detailsView.frame.size.width/2)-10,phonenoLblSuggestedSize.height+5)];
    [detailsView setFrame:CGRectMake(-3, 200, printview.frame.size.width+7, phonenoLbl.frame.origin.y+phonenoLbl.frame.size.height+20)];

    UILabel * itemdet = [[[UILabel alloc] init] autorelease];
    [itemdet setText:@"Item Name"];
    [itemdet setFont:[UIFont fontWithName:appFontBold size:delegate.titleSize]];
    [itemdet setTextColor:headercolor];
    [itemdet setFrame:CGRectMake(10, detailsView.frame.origin.y+detailsView.frame.size.height + 20, (detailsView.frame.size.width/2)-10, 30)];
    [printview addSubview:itemdet];
    
    UILabel * itemname = [[[UILabel alloc] init] autorelease];
    [itemname setText:[delegate attributestringtostring:[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"itemname"]]];
    itemname.backgroundColor = clearcolor;
    [itemname setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
    itemname.lineBreakMode = NSLineBreakByWordWrapping;
    itemname.numberOfLines = 0;
    [itemname setTextColor:headercolor];
    [itemname setFrame:CGRectMake(10, itemdet.frame.origin.y+itemdet.frame.size.height, (detailsView.frame.size.width/2)-20, itemname.intrinsicContentSize.height+5)];
    [printview addSubview:itemname];
    
    UILabel * pricelabel = [[[UILabel alloc] init] autorelease];
    [pricelabel setText:[NSString stringWithFormat:@"Item Unitprice"]];
    [itemdet setFont:[UIFont fontWithName:appFontBold size:delegate.titleSize]];
    [itemdet setTextColor:headercolor];
    [pricelabel setFrame:CGRectMake((detailsView.frame.size.width/2),detailsView.frame.origin.y+detailsView.frame.size.height+20,(detailsView.frame.size.width/2)-20,30)];
    [printview addSubview:pricelabel];
    
    UILabel * priceamtlabel = [[[UILabel alloc] init] autorelease];
    [priceamtlabel setText:[NSString stringWithFormat:@"%@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"price"] doubleValue]]];
    [priceamtlabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    [priceamtlabel setTextAlignment:NSTextAlignmentRight];
    [priceamtlabel setTextColor:headercolor];
    [priceamtlabel setFrame:CGRectMake((detailsView.frame.size.width/2),detailsView.frame.origin.y+detailsView.frame.size.height+20,(detailsView.frame.size.width/2)-20,30)];
    [printview addSubview:priceamtlabel];
    
    UILabel * shippinglabel = [[[UILabel alloc] init] autorelease];
    [shippinglabel setText:[NSString stringWithFormat:@"Shipping Fee"]];
    [shippinglabel setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
    [shippinglabel setTextColor:headercolor];
    [shippinglabel setFrame:CGRectMake((detailsView.frame.size.width/2),priceamtlabel.frame.origin.y+priceamtlabel.frame.size.height,(detailsView.frame.size.width/2)-20,30)];
    [printview addSubview:shippinglabel];
    
    UILabel * shippingamtlabel = [[[UILabel alloc] init] autorelease];
    [shippingamtlabel setText:[NSString stringWithFormat:@"%@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"shipping_cost"] doubleValue]]];
    [itemdet setFont:[UIFont fontWithName:appFontBold size:delegate.titleSize]];
    [shippingamtlabel setTextAlignment:NSTextAlignmentRight];
    [shippingamtlabel setTextColor:headercolor];
    [shippingamtlabel setFrame:CGRectMake((detailsView.frame.size.width/2),priceamtlabel.frame.origin.y+priceamtlabel.frame.size.height,(detailsView.frame.size.width/2)-20,30)];
    [printview addSubview:shippingamtlabel];
    
    UIView *lineviewone = [[[UIView alloc] init] autorelease];
    [lineviewone setBackgroundColor:BackGroundColor];
    [lineviewone setFrame:CGRectMake((detailsView.frame.size.width/2),shippingamtlabel.frame.origin.y+shippingamtlabel.frame.size.height+5,(detailsView.frame.size.width/2)-20,1)];
    [printview addSubview:lineviewone];
    
    UILabel * ordertotlabel = [[[UILabel alloc] init] autorelease];
    [ordertotlabel setText:[NSString stringWithFormat:@"Total Price"]];
    [ordertotlabel setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
    [ordertotlabel setTextColor:headercolor];
    [ordertotlabel setFrame:CGRectMake((detailsView.frame.size.width/2),lineviewone.frame.origin.y+lineviewone.frame.size.height,(detailsView.frame.size.width/2)-20,30)];
    [printview addSubview:ordertotlabel];
    
    UILabel * ordertotamtlabel = [[[UILabel alloc] init] autorelease];
    [ordertotamtlabel setText:[NSString stringWithFormat:@"%@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[orderDetailArray objectAtIndex:0] objectForKey:@"price"] doubleValue]]];
    [ordertotamtlabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    [ordertotamtlabel setTextAlignment:NSTextAlignmentRight];
    [ordertotamtlabel setTextColor:headercolor];
    [ordertotamtlabel setFrame:CGRectMake((detailsView.frame.size.width/2),lineviewone.frame.origin.y+lineviewone.frame.size.height,(detailsView.frame.size.width/2)-20,40)];
    [printview addSubview:ordertotamtlabel];

    UIView *lineviewtwo = [[[UIView alloc] init] autorelease];
    [lineviewtwo setBackgroundColor:BackGroundColor];
    [lineviewtwo setFrame:CGRectMake((detailsView.frame.size.width/2),ordertotamtlabel.frame.origin.y+ordertotamtlabel.frame.size.height,(detailsView.frame.size.width/2)-20,1)];
    [printview addSubview:lineviewtwo];

}

-(void) searchPageTapped
{
   /* UIGraphicsBeginImageContext(self.view.bounds.size);
    
//    [self.view.layer renderInContext:UIGraphicsGetCurrentContext()];
//    
//    UIImage *screenShot = UIGraphicsGetImageFromCurrentImageContext();
//    UIGraphicsEndImageContext();
//    UIImageView *pickImage = [[UIImageView alloc]init];
//    [pickImage setImage:screenShot];
//    
//    [self createPDFfromUIView:pickImage saveToDocumentsWithFileName:@"Print"];
//    
    
    NSString *path = [[NSBundle mainBundle] pathForResource:@"page-0" ofType:@"jpg"];
    
    //    UIImage *image = _imageView.image;
    
    NSData *dataFromPath = [NSData dataWithData:UIImagePNGRepresentation([self imageWithView:orderDetailTableview])];
    UIPrintInteractionController *printController = [UIPrintInteractionController sharedPrintController];
    
    if(printController && [UIPrintInteractionController canPrintData:dataFromPath]) {
        printController.delegate = self;
        
        UIPrintInfo *printInfo = [UIPrintInfo printInfo];
        printInfo.outputType = UIPrintInfoOutputGeneral;
        printInfo.jobName = [path lastPathComponent];
        printInfo.duplex = UIPrintInfoDuplexLongEdge;
        
        printController.printInfo = printInfo;
//        printController.showsPageRange = YES;
        printController.printingItem = dataFromPath;
        void (^completionHandler)(UIPrintInteractionController *, BOOL, NSError *) = ^(UIPrintInteractionController *printController, BOOL completed, NSError *error) {
            if (!completed && error) {
            }
        };
//        [printController presentFromRect:CGRectMake(225,0,90,44) inView:self.view animated:YES completionHandler:completionHandler];
        [printController presentAnimated:NO completionHandler:completionHandler];

    } else {
        NSLog(@"Your device is not configured for printing");
    } */
    
    [self createPDFfromUIView:printview saveToDocumentsWithFileName:@"yourPDF.pdf"];
    
    NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = [paths objectAtIndex:0];
    NSString *path = [documentsDirectory stringByAppendingPathComponent:@"yourPDF.pdf"];
    NSData *myData = [NSData dataWithContentsOfFile: path];
    
    UIPrintInteractionController *pic = [UIPrintInteractionController sharedPrintController];
    if(pic && [UIPrintInteractionController canPrintData: myData] ) {
        
        pic.delegate = self;
        
        UIPrintInfo *printInfo = [UIPrintInfo printInfo];
        printInfo.outputType = UIPrintInfoOutputGeneral;
        printInfo.jobName = [path lastPathComponent];
        printInfo.duplex = UIPrintInfoDuplexLongEdge;
        pic.printInfo = printInfo;
        pic.showsPageRange = YES;
        pic.printingItem = myData;
        
        void (^completionHandler)(UIPrintInteractionController *, BOOL, NSError *) = ^(UIPrintInteractionController *pic, BOOL completed, NSError *error) {
            //self.content = nil;
            if(!completed && error){
                
                NSLog(@"Print Error: %@", error);
            }
        };
        
        [pic presentAnimated:YES completionHandler:completionHandler];
        
    }
}


-(void)createPDFfromUIView:(UIView*)aView saveToDocumentsWithFileName:(NSString*)aFilename

{
    NSMutableData *pdfData = [NSMutableData data];
    
    UIGraphicsBeginPDFContextToData(pdfData, aView.bounds, nil);
    UIGraphicsBeginPDFPage();
    CGContextRef pdfContext = UIGraphicsGetCurrentContext();
    
    
    [aView.layer renderInContext:pdfContext];
    UIGraphicsEndPDFContext();
    
    NSArray* documentDirectories = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask,YES);
    
    NSString* documentDirectory = [documentDirectories objectAtIndex:0];
    NSString* documentDirectoryFilename = [documentDirectory stringByAppendingPathComponent:aFilename];
    NSString *file = [documentDirectory stringByAppendingPathComponent:@"yourPDF.pdf"];
    NSURL *urlPdf = [NSURL fileURLWithPath: file];
    
    [pdfData writeToFile:documentDirectoryFilename atomically:YES];
    NSLog(@"documentDirectoryFileName: %@",documentDirectoryFilename);
    
}
- (UIImage *) imageWithView:(UIView *)view
{
 
    CGRect frame = printview.frame;
    frame.size.height = printview.frame.size.height;
    printview.frame = frame;
    
    UIGraphicsBeginImageContext(printview.bounds.size);
    [printview.layer renderInContext:UIGraphicsGetCurrentContext()];
    
    UIImage *saveImage = UIGraphicsGetImageFromCurrentImageContext();
    
    UIGraphicsEndImageContext();
    
    return saveImage;
}

-(NSMutableData *)createPDFDatafromUIView:(UIView*)aView
{
    // Creates a mutable data object for updating with binary data, like a byte array
    NSMutableData *pdfData = [NSMutableData data];
    // Points the pdf converter to the mutable data object and to the UIView to be converted
    UIGraphicsBeginPDFContextToData(pdfData, aView.bounds, nil);
    UIGraphicsBeginPDFPage();
    CGContextRef pdfContext = UIGraphicsGetCurrentContext();
    // draws rect to the view and thus this is captured by UIGraphicsBeginPDFContextToData
    [aView.layer renderInContext:pdfContext];
    // remove PDF rendering context
    UIGraphicsEndPDFContext();
    return pdfData;
}
- (UIViewController *)printInteractionControllerParentViewController:   (UIPrintInteractionController *)printInteractionController
{
    return self.navigationController;
}
- (void)printInteractionControllerDidPresentPrinterOptions:(UIPrintInteractionController *)printInteractionController
{
    // self.navigationController.topViewController.navigationController.navigationBar.tintColor=[UIColor redColor];
    self.navigationController.navigationBar.tintColor = AppThemeColor;
    
    // self.navigationController.topViewController.navigationController.navigationBar.barTintColor=[UIColor purpleColor];
    self.navigationController.topViewController.navigationController.navigationBar.tintColor=headercolor;
}

-(void) backBtnClicked
{
    [delegate.mysaleParticularArray replaceObjectAtIndex:0 withObject:[orderDetailArray objectAtIndex:0]];
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - popup
-(void) MoreBtnPopup:(id)sender
{
  
    MoreViewPopup = [[[UIView alloc] init] autorelease];
    [MoreViewPopup setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [MoreViewPopup setBackgroundColor:[UIColor colorWithRed:0/255.0f green:0/255.0f blue:0/255.0f alpha:0.2f]];
    
    self.popup = [KOPopupView popupView];
    [self.popup.handleView addSubview:MoreViewPopup];
    MoreViewPopup.center = CGPointMake(self.popup.handleView.frame.size.width/2.0,
                                       self.popup.handleView.frame.size.height/2.0);
    
    UIButton * closepopupBtn = [[[UIButton alloc] init] autorelease];
    [closepopupBtn setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    [closepopupBtn addTarget:self action:@selector(closePopup) forControlEvents:UIControlEventTouchUpInside];
    [MoreViewPopup addSubview:closepopupBtn];
    
    UIButton * shippingdetBtn = [[[UIButton alloc] init] autorelease];
    [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-280, delegate.windowWidth-20, 60)];
    [shippingdetBtn setTitleColor:headercolor forState:UIControlStateNormal];
    [shippingdetBtn setBackgroundColor:opwhitecolor];
    [shippingdetBtn setTitle:[delegate.languageDict objectForKey:@"shippingdetails"] forState:UIControlStateNormal];
    [shippingdetBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [shippingdetBtn.layer setCornerRadius:2];
    [shippingdetBtn.layer setMasksToBounds:YES];
    [MoreViewPopup addSubview:shippingdetBtn];
    
    UIButton * changeStatusBtn = [[[UIButton alloc] init] autorelease];
    [changeStatusBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
    [changeStatusBtn setTitleColor:headercolor forState:UIControlStateNormal];
    [changeStatusBtn setBackgroundColor:opwhitecolor];
    [changeStatusBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [changeStatusBtn.layer setCornerRadius:2];
    [changeStatusBtn.layer setMasksToBounds:YES];
    [MoreViewPopup addSubview:changeStatusBtn];
    
  
    
    UIButton * cancelBtn = [[[UIButton alloc] init] autorelease];
    [cancelBtn setFrame:CGRectMake(10, delegate.windowHeight-80, delegate.windowWidth-20, 60)];
    [cancelBtn addTarget:self action:@selector(closePopup) forControlEvents:UIControlEventTouchUpInside];
    [cancelBtn setBackgroundColor:AppThemeColor];
    [cancelBtn setTitle:[delegate.languageDict objectForKey:@"cancel"] forState:UIControlStateNormal];
    [cancelBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [cancelBtn.layer setCornerRadius:2];
    [cancelBtn.layer setMasksToBounds:YES];
    [MoreViewPopup addSubview:cancelBtn];
    [self.popup show];
    
    
    if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"cancelled"]){
        [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 0)];
        [changeStatusBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];

    }
    else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"pending"]){
        
        [changeStatusBtn setTitle:[delegate.languageDict objectForKey:@"markasprocessing"] forState:UIControlStateNormal];
        [changeStatusBtn addTarget:self action:@selector(markasProccessBtnTapped) forControlEvents:UIControlEventTouchUpInside];

        [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 0)];
        [changeStatusBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
    }
    else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"processing"]){
        [changeStatusBtn setTitle:[delegate.languageDict objectForKey:@"markasshipped"] forState:UIControlStateNormal];
        [changeStatusBtn addTarget:self action:@selector(editshippingBtnTapped) forControlEvents:UIControlEventTouchUpInside];

        [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 0)];
        [changeStatusBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
    }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]){
        [changeStatusBtn setTitle:[delegate.languageDict objectForKey:@"claim"] forState:UIControlStateNormal];
        [shippingdetBtn addTarget:self action:@selector(editshippingBtnTapped) forControlEvents:UIControlEventTouchUpInside];
        [shippingdetBtn setTitle:[delegate.languageDict objectForKey:@"edittracking"] forState:UIControlStateNormal];
        
        if([[[[orderDetailArray objectAtIndex:0] objectForKey:@"claim"]uppercaseString] isEqualToString:@"TRUE"]){
            [changeStatusBtn addTarget:self action:@selector(markasclaimBtnTapped) forControlEvents:UIControlEventTouchUpInside];
            [changeStatusBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
            [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
            

        }else{

            [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];

            [changeStatusBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];

        }

    }
    else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"]){
        [shippingdetBtn addTarget:self action:@selector(shippingBtnTapped) forControlEvents:UIControlEventTouchUpInside];

        [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
        [changeStatusBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];
    }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"]){
        [shippingdetBtn addTarget:self action:@selector(shippingBtnTapped) forControlEvents:UIControlEventTouchUpInside];

        [shippingdetBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
        [changeStatusBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];
    }
}

-(void) MoreBtnPopupNew:(id)sender
{
    
    int section = (int)[sender tag]/100;
    int index =((int)[sender tag] - (section*100))-1;
    
    NSLog(@"section:%d",section);
    NSLog(@"index:%d",index);

    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        // Cancel button tappped.
//        statusBar.backgroundColor = AppThemeColor;
        [self dismissViewControllerAnimated:YES completion:^{
        }];
    }]];
    

    if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"cancelled"]){
     
    }
    else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"pending"]){

        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"markasprocessing"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self markasProccessBtnTapped];
            [self.view endEditing:YES];
        }]];
    }
    else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"processing"]){
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"markasshipped"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self editshippingBtnTapped];
            [self.view endEditing:YES];
        }]];
    }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]){
   
        if([[[[orderDetailArray objectAtIndex:0] objectForKey:@"claim"]uppercaseString] isEqualToString:@"TRUE"]){
            [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"claim"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                [self markasclaimBtnTapped];
                [self.view endEditing:YES];
            }]];
            [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"edittracking"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                [self editshippingBtnTapped];
                [self.view endEditing:YES];
            }]];
            
            
        }else{
            
            [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"edittracking"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                [self editshippingBtnTapped];
                [self.view endEditing:YES];
            }]];
            
        }
        
    }
    else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"]){
        
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"shippingdetails"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self shippingBtnTapped];
            [self.view endEditing:YES];
        }]];
        
    }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"]){
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"shippingdetails"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self shippingBtnTapped];
            [self.view endEditing:YES];
        }]];
    }
    [self presentViewController:actionSheet animated:YES completion:nil];

}

-(void)closePopup
{

    [self.popup hideAnimated:TRUE];
}

-(void) ShowMorePopup{
    [self.popup show];
}

#pragma mark - Popup action
-(void) shippingBtnTapped
{
    [self closePopup];
    shippingDetail * pageObj = [[shippingDetail alloc]initWithNibName:@"shippingDetail" bundle:nil];
    [pageObj loadtrackValues:[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"] type:@"mysale"];
    [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj release];
}
-(void) editshippingBtnTapped
{
    [self closePopup];
    shippedFlag = YES;
    EditTrackDetail * pageObj = [[EditTrackDetail alloc]initWithNibName:@"EditTrackDetail" bundle:nil];
    [pageObj loadtrackValues:[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"] type:@"mysale"];
    [self.navigationController pushViewController:pageObj animated:YES];
    [pageObj release];
}

-(void) markasProccessBtnTapped
{
    
    if([_bankcheck isEqual: @""]){
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"ad_bank_ac"]
                                    
                                     message:[delegate.languageDict objectForKey:@"added_your_Bank"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"add"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
            PaymentInfoPage * stripeInfo = [[PaymentInfoPage alloc]initWithNibName:@"PaymentInfoPage" bundle:nil];
            //add
            [stripeInfo redirecttoCheckouts:@"paymentinfo"];

            stripeInfo.delegate = self;
            [self.navigationController pushViewController:stripeInfo animated:YES];
                                    }];
        UIAlertAction* noButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
            [self dismissViewControllerAnimated:YES completion:nil];
            
                                    }];
        [alert addAction:noButton];
        [alert addAction:yesButton];
        
        
        [self presentViewController:alert animated:YES completion:nil];
        
    }else {
        [self closePopup];
        status = @"processing";
        [self orderstatus:apiusername api_password:apipassword orderid:[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"] chstatus:@"processing" subject:@"" message:@"" id:@"" shippingdate:@"" couriername:@"" courierservice:@"" trackid:@"" notes:@""];
    }
    
    
}

- (void) loadUserProfile
{
//    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];

        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@profile",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&user_name=",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"]];
        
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
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                            [delegate.UserDetailArray removeAllObjects];
                            [delegate.UserDetailArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                            [delegate.userDetailTempArray removeAllObjects];
                            [delegate.userDetailTempArray addObjectsFromArray:[delegate.defensiveClassObj profileParsing:[responseDictionary objectForKey:@"result"]]];
                        if([_bankcheck isEqualToString:@"Account added"]){
                            
                        }else{
                        _bankcheck = [[[responseDictionary objectForKey:@"result"]objectForKey:@"kevin_payment_details"]objectForKey:@"bank_account_name"];
                        }
                        
                       
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
    
        [dataTask resume];
}


-(void) markasclaimBtnTapped
{
    [self closePopup];

    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:nil
                                 message:@"Are you sure, you want to claim the order?"
                                 preferredStyle:UIAlertControllerStyleAlert];
    
    
    
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    status = @"claim";
                                    
                                    [self orderstatus:apiusername api_password:apipassword orderid:[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"] chstatus:@"claim" subject:@"" message:@"" id:@"" shippingdate:@"" couriername:@"" courierservice:@"" trackid:@"" notes:@""];
                                }];
    
    UIAlertAction* noButton = [UIAlertAction
                               actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                               style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction * action) {
                                   //Handle no, thanks button
                               }];
    
    [alert addAction:yesButton];
    [alert addAction:noButton];
    [self presentViewController:alert animated:YES completion:nil];


    
}

#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [self.view addSubview:_multiColorLoader];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}
-(void) startLoadig
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [orderDetailTableview setHidden:YES];
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [orderDetailTableview setHidden:NO];
}

#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}


-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row==0){
        return 300;
    }else if(indexPath.row==1){
        
        if ([[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"nickname"]  isEqualToString: @"Json Error"]){
            //[[delegate.buynowArray objectAtIndex:0] objectForKey:@"address"]
            CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point_operator"] font:[UIFont fontWithName:appFontBold size:delegate.titleSize] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            
            CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point_operator"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point_operator"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            
            CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point_operator"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point_operator"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            
           
            
            CGFloat height =  nicknameLblSuggestedSize.height
            + fullnameLblSuggestedSize.height
            + address1LblSuggestedSize.height
            + cityLblSuggestedSize.height
            + phonenoLblSuggestedSize.height ;
            
            return height+180;
        }else{
        
        
       
        CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"name"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"address1"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        
        CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"city"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize countryLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"country"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize postalLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"zipcode"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"phone"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        
        CGFloat height =
         fullnameLblSuggestedSize.height
        + address1LblSuggestedSize.height
        + cityLblSuggestedSize.height
        + postalLblSuggestedSize.height
        + countryLblSuggestedSize.height
        + phonenoLblSuggestedSize.height + 20;

            return height+ 200;
        }
    }else if(indexPath.row==2){
        return 230;
    }
    return 5;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return 3;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cellIdentifier";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    UIView * contentView = [[[UIView alloc] init] autorelease];
    [contentView setBackgroundColor:whitecolor];
    [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 450)];
    
    if(indexPath.row==0){
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 300)];
        
        UIImageView * Itemimage = [[[UIImageView alloc]init]autorelease];
        [Itemimage setContentMode:UIViewContentModeScaleAspectFill];
        Itemimage.layer.masksToBounds=YES;
        [Itemimage setFrame:CGRectMake(0, 0, delegate.windowWidth, 200)];
        [Itemimage sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"orderImage"]]] placeholderImage:[UIImage imageNamed:@"defaultuser"]];
        [contentView addSubview:Itemimage];
        
        UILabel * itemLabel = [[[UILabel alloc] init] autorelease];
        [itemLabel setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"itemname"]];
        [itemLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
        [itemLabel setTextColor:headercolor];
        [itemLabel setFrame:CGRectMake(20, 205, delegate.windowWidth-40, 35)];
        [contentView addSubview:itemLabel];
        
        UILabel * pricelabel = [[[UILabel alloc] init] autorelease];
        [pricelabel setText:[NSString stringWithFormat:@"%@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"price"] doubleValue]]];
        [pricelabel setFont:[UIFont fontWithName:appFontBold size:22]];
        [pricelabel setTextColor:headercolor];
        [pricelabel setFrame:CGRectMake(20, 235, delegate.windowWidth-40, 30)];
        [contentView addSubview:pricelabel];
        
        UILabel * statusLabel = [[[UILabel alloc] init] autorelease];
        [statusLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
        [statusLabel setTextColor:whitecolor];
        [statusLabel setTextAlignment:NSTextAlignmentCenter];
        [contentView addSubview:statusLabel];
        NSString * statusstr = @"";
        if([[[orderDetailArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"cancelled"]){
            statusstr = [delegate.languageDict objectForKey:@"Order Canceled"];
            [statusLabel setBackgroundColor:redcolor];
        }else if([[[orderDetailArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"pending"]){
            statusstr = [delegate.languageDict objectForKey:@"Pending"];
            [statusLabel setBackgroundColor:headercolor];
        }else if([[[orderDetailArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"processing"]){
            statusstr = [delegate.languageDict objectForKey:@"Under Processing"];
            [statusLabel setBackgroundColor:headercolor];
        }else if([[[orderDetailArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"delivered"]){
            statusstr = [delegate.languageDict objectForKey:@"Item delivered"];
            [statusLabel setBackgroundColor:AppThemeColor];
        }else if([[[orderDetailArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"paid"]){
            statusstr = [delegate.languageDict objectForKey:@"Paid"];
            [statusLabel setBackgroundColor:AppThemeColor];
        }else if([[[orderDetailArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"claimed"]){
            statusstr = [delegate.languageDict objectForKey:@"Claimed"];
            [statusLabel setBackgroundColor:AppThemeColor];
        }else if([[[orderDetailArray objectAtIndex:indexPath.row] objectForKey:@"status"] isEqualToString:@"shipped"]){
            statusstr = [delegate.languageDict objectForKey:@"Item shipped"];
            [statusLabel setBackgroundColor:soldOutColor];
        }
        
        [statusLabel setText:statusstr];
        statusLabel.layer.cornerRadius=3;
        statusLabel.layer.masksToBounds=YES;
        [statusLabel setFrame:CGRectMake(20, 265, statusLabel.intrinsicContentSize.width+20, 25)];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [itemLabel setTextAlignment:NSTextAlignmentRight];
            [pricelabel setTextAlignment:NSTextAlignmentRight];
            [statusLabel setFrame:CGRectMake(delegate.windowWidth-(statusLabel.intrinsicContentSize.width+40), 265, statusLabel.intrinsicContentSize.width+20, 25)];
            
        }
    }else if(indexPath.row==1){
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 470)];
        UILabel * sellernameLbl = [[[UILabel alloc] init] autorelease];
        [sellernameLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"buyername"]]];
        [sellernameLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [sellernameLbl setTextColor:filterHeadercolor];
        [sellernameLbl setFrame:CGRectMake(20, 5, 125, 20)];
        [contentView addSubview:sellernameLbl];
        
        UILabel * sellerLabel = [[[UILabel alloc] init] autorelease];
        [sellerLabel setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"buyer_name"]];
        [sellerLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
        [sellerLabel setTextColor:headercolor];
        [sellerLabel setFrame:CGRectMake(20, 25, 125, 20)];
        [contentView addSubview:sellerLabel];
        
        UIView *lineview = [[[UIView alloc] init] autorelease];
        [lineview setBackgroundColor:BackGroundColor];
        [lineview setFrame:CGRectMake(150, 5, 0.5, 40)];
        [contentView addSubview:lineview];
        
        UILabel * paymentLabel = [[[UILabel alloc] init] autorelease];
        [paymentLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"paymenttype"]]];
        [paymentLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
        [paymentLabel setTextColor:filterHeadercolor];
        [paymentLabel setFrame:CGRectMake(175, 5, 150, 20)];
        [contentView addSubview:paymentLabel];
        
        UILabel * paymentlbl = [[[UILabel alloc] init] autorelease];
        [paymentlbl setText:[[orderDetailArray objectAtIndex:0] objectForKey:@"payment_type"]];
        [paymentlbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [paymentlbl setTextColor:headercolor];
        [paymentlbl setFrame:CGRectMake(175, 25, 150, 20)];
        [contentView addSubview:paymentlbl];
        
        UIView *lineviewTwo = [[[UIView alloc] init] autorelease];
        [lineviewTwo setBackgroundColor:BackGroundColor];
        [lineviewTwo setFrame:CGRectMake(20, 55, delegate.windowWidth-40, 0.5)];
        [contentView addSubview:lineviewTwo];
        
        UILabel * orderLbl = [[[UILabel alloc] init] autorelease];
        [orderLbl setText:[NSString stringWithFormat:@"%@",@"ORDER ID"]];
        [orderLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [orderLbl setTextColor:filterHeadercolor];
        [orderLbl setFrame:CGRectMake(20, 65, 125, 20)];
        [contentView addSubview:orderLbl];
        
        UILabel * orderIDLbl = [[[UILabel alloc] init] autorelease];
        [orderIDLbl setText:[NSString stringWithFormat:@"%@",[[orderDetailArray objectAtIndex:0] objectForKey:@"orderid"]]];
        [orderIDLbl setFont:[UIFont fontWithName:appFontRegular size:18]];
        [orderIDLbl setTextColor:headercolor];
        [orderIDLbl setFrame:CGRectMake(20, 90, 200, 20)];
        [contentView addSubview:orderIDLbl];
        
        UIView *orderlineview = [[[UIView alloc] init] autorelease];
        [orderlineview setBackgroundColor:BackGroundColor];
        [orderlineview setFrame:CGRectMake(150, 65, 0.5, 40)];
        [contentView addSubview:orderlineview];
        
        UILabel * TransactionLbl = [[[UILabel alloc] init] autorelease];
        [TransactionLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"Transaction_id"]]];
        [TransactionLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
        [TransactionLbl setTextColor:filterHeadercolor];
        [TransactionLbl setFrame:CGRectMake(175, 62, 200, 20)];
        [contentView addSubview:TransactionLbl];
        
        UILabel * TransactionIDLbl = [[[UILabel alloc] init] autorelease];
        [TransactionIDLbl setText:[[orderDetailArray objectAtIndex:0] objectForKey:@"transaction_id"]];
        [TransactionIDLbl setFont:[UIFont fontWithName:appFontRegular size:14]];
        [TransactionIDLbl setTextColor:headercolor];
        [TransactionIDLbl setNumberOfLines:2];
        [TransactionIDLbl setFrame:CGRectMake(175, 78, delegate.windowWidth- 180, 40)];
        [contentView addSubview:TransactionIDLbl];

        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [sellernameLbl setTextAlignment:NSTextAlignmentRight];
            [sellerLabel setTextAlignment:NSTextAlignmentRight];
            [paymentLabel setTextAlignment:NSTextAlignmentRight];
            [paymentlbl setTextAlignment:NSTextAlignmentRight];
            [orderLbl setTextAlignment:NSTextAlignmentRight];
            [orderIDLbl setTextAlignment:NSTextAlignmentRight];
            [TransactionLbl setTextAlignment:NSTextAlignmentRight];
            [TransactionIDLbl setTextAlignment:NSTextAlignmentRight];
            
            [sellernameLbl setFrame:CGRectMake(delegate.windowWidth-170, 5, 150, 20)];
            [sellerLabel setFrame:CGRectMake(delegate.windowWidth-170, 25, 150, 20)];
            [lineview setFrame:CGRectMake(delegate.windowWidth-170, 5, 0.5, 40)];
            [paymentLabel setFrame:CGRectMake(20, 5, delegate.windowWidth-210, 20)];
            [paymentlbl setFrame:CGRectMake(20, 25, delegate.windowWidth-210, 20)];
            
            [orderLbl setFrame:CGRectMake(delegate.windowWidth-170, 65, 150, 20)];
            [orderIDLbl setFrame:CGRectMake(delegate.windowWidth-170, 90, 150, 20)];
            [orderlineview setFrame:CGRectMake(delegate.windowWidth-170, 65, 0.5, 40)];
            [TransactionLbl setFrame:CGRectMake(20, 65, delegate.windowWidth-210, 20)];
            [TransactionIDLbl setFrame:CGRectMake(20, 90, delegate.windowWidth-210, 20)];
        }

        
        UIView *lineviewThree = [[[UIView alloc] init] autorelease];
        [lineviewThree setBackgroundColor:BackGroundColor];
        [lineviewThree setFrame:CGRectMake(20, 120, delegate.windowWidth-40, 0.5)];
        [contentView addSubview:lineviewThree];
        
        {
            CGFloat width = (delegate.windowWidth-40)/3;
            UILabel * orderdtLabel = [[[UILabel alloc] init] autorelease];
            [orderdtLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"orderdate"]]];
            [orderdtLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
            [orderdtLabel setTextColor:filterHeadercolor];
            [orderdtLabel setFrame:CGRectMake(20, 130, width, 20)];
            [contentView addSubview:orderdtLabel];
            
            double unixTimeStamp1 = [[[orderDetailArray objectAtIndex:0] objectForKey:@"saledate"] doubleValue];
            NSTimeInterval _interval=unixTimeStamp1;
            NSDate *date1 = [NSDate dateWithTimeIntervalSince1970:_interval];
            NSDateFormatter *_formatter=[[NSDateFormatter alloc]init];
            [_formatter setLocale:[NSLocale currentLocale]];
            [_formatter setDateFormat:@"MMM dd yyyy"];
            NSString *_date=[self changeMonth:[_formatter stringFromDate:date1]];
            
            UILabel * orderDateLabel = [[[UILabel alloc] init] autorelease];
            [orderDateLabel setText:[_date uppercaseString]];
            [orderDateLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            [orderDateLabel setTextColor:headercolor];
            [orderDateLabel setFrame:CGRectMake(20, 150, delegate.windowWidth-40, 20)];
            [contentView addSubview:orderDateLabel];
            
            UIView *orderlineview = [[[UIView alloc] init] autorelease];
            [orderlineview setBackgroundColor:lineviewColor];
            [orderlineview setFrame:CGRectMake(width, 160, 5, 2)];
            
            UILabel * shippeddtLabel = [[[UILabel alloc] init] autorelease];
            [shippeddtLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"shippeddate"]]];
            [shippeddtLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
            [shippeddtLabel setTextColor:filterHeadercolor];
            [shippeddtLabel setFrame:CGRectMake(width +25, 130, width, 20)];
            
            UILabel * shippedDateLabel = [[[UILabel alloc] init] autorelease];
            [shippedDateLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            [shippedDateLabel setTextColor:headercolor];
            [shippedDateLabel setFrame:CGRectMake(width +25, 150, delegate.windowWidth-40, 20)];
            
            if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"] || ([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]) || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"]){
//                [contentView addSubview:orderlineview];
                [contentView addSubview:shippeddtLabel];
                [contentView addSubview:shippedDateLabel];
                
                double shippedunixTimeStamp1 = [[[[orderDetailArray objectAtIndex:0] objectForKey:@"trackingdetails"] objectForKey:@"shippingdate"] doubleValue];
                NSTimeInterval _intervalshipped=shippedunixTimeStamp1;
                NSDate *shippeddate1 = [NSDate dateWithTimeIntervalSince1970:_intervalshipped];
                NSDateFormatter *_formattershipped=[[NSDateFormatter alloc]init];
                [_formattershipped setLocale:[NSLocale currentLocale]];
                [_formattershipped setDateFormat:@"MMM dd yyyy"];
                NSString *_dateshipped=[self changeMonth:[_formattershipped stringFromDate:shippeddate1]];
                [shippedDateLabel setText:[_dateshipped uppercaseString]];
                
                
            }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]){
                
            }
            
            UIView *shippedlineview = [[[UIView alloc] init] autorelease];
            [shippedlineview setBackgroundColor:lineviewColor];
            [shippedlineview setFrame:CGRectMake((width+5)*2, 160, 5, 2)];
            
            UILabel * deliverdtLabel = [[[UILabel alloc] init] autorelease];
            [deliverdtLabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"deliverydate"]]];
            [deliverdtLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
            [deliverdtLabel setTextColor:filterHeadercolor];
            [deliverdtLabel setFrame:CGRectMake(width*2 +25, 130, width, 20)];
            
            
            UILabel * deliverDateLabel = [[[UILabel alloc] init] autorelease];
            [deliverDateLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            [deliverDateLabel setTextColor:headercolor];
            [deliverDateLabel setFrame:CGRectMake(width*2 +25, 150, delegate.windowWidth-40, 20)];
            
            // || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"]
            if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"]){
                if([[NSString stringWithFormat:@"%@",[[orderDetailArray objectAtIndex:0] objectForKey:@"deliverydate"]] isEqualToString:@""] || [[NSString stringWithFormat:@"%@",[[orderDetailArray objectAtIndex:0] objectForKey:@"deliverydate"]] isEqualToString:@"0"]){
                    
                }else{
//                [contentView addSubview:shippedlineview];
                [contentView addSubview:deliverdtLabel];
                [contentView addSubview:deliverDateLabel];
                }
                double deliverunixTimeStamp1 = [[[orderDetailArray objectAtIndex:0] objectForKey:@"deliverydate"] doubleValue];
                NSTimeInterval _intervaldeliver=deliverunixTimeStamp1;
                NSDate *deliverdate1 = [NSDate dateWithTimeIntervalSince1970:_intervaldeliver];
                NSDateFormatter *_formatterdeliver=[[NSDateFormatter alloc]init];
                [_formatterdeliver setLocale:[NSLocale currentLocale]];
                [_formatterdeliver setDateFormat:@"MMM dd yyyy"];
                NSString *_datedeliver=[self changeMonth:[_formatterdeliver stringFromDate:deliverdate1]];
                [deliverDateLabel setText:[_datedeliver uppercaseString]];
                
            }else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]){
                
            }
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [orderdtLabel setTextAlignment:NSTextAlignmentRight];
                [orderDateLabel setTextAlignment:NSTextAlignmentRight];
                [shippeddtLabel setTextAlignment:NSTextAlignmentRight];
                [shippedDateLabel setTextAlignment:NSTextAlignmentRight];
                [deliverdtLabel setTextAlignment:NSTextAlignmentRight];
                [deliverDateLabel setTextAlignment:NSTextAlignmentRight];
                
                [orderdtLabel setFrame:CGRectMake(delegate.windowWidth-(width+20), 130, width-5, 20)];
                [orderDateLabel setFrame:CGRectMake(delegate.windowWidth-(width+20), 150, width-5, 20)];
                [shippeddtLabel setFrame:CGRectMake(delegate.windowWidth-(width*2+10), 130, width-5, 20)];
                [shippedDateLabel setFrame:CGRectMake(delegate.windowWidth-(width*2+10), 150, width-5, 20)];
                [deliverdtLabel setFrame:CGRectMake(20, 130, width-5, 20)];
                [deliverDateLabel setFrame:CGRectMake(20, 150, width-5, 20)];
                [orderlineview setFrame:CGRectMake(delegate.windowWidth-(width+10), 160, 5, 2)];
                [shippedlineview setFrame:CGRectMake(delegate.windowWidth-(width*2+10), 160, 5, 2)];
            }

        }
        
        UIView *lineviewFour = [[[UIView alloc] init] autorelease];
        [lineviewFour setBackgroundColor:BackGroundColor];
        [lineviewFour setFrame:CGRectMake(20, 180, delegate.windowWidth-40, 0.5)];
        [contentView addSubview:lineviewFour];
        {
            UILabel * deliveradrsLbl = [[[UILabel alloc] init] autorelease];
            [deliveradrsLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"deliveryaddress"]]];
            [deliveradrsLbl setFont:[UIFont fontWithName:appFontRegular size:12]];
            [deliveradrsLbl setTextColor:filterHeadercolor];
            [deliveradrsLbl setFrame:CGRectMake(20, 190, delegate.windowWidth-40, 20)];
            [contentView addSubview:deliveradrsLbl];
            
            
            if ([[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"name"]  isEqual: @"Json Error"]){
                
                UILabel * titleLbl = [[[UILabel alloc]init]autorelease];
                titleLbl.backgroundColor = clearcolor;
                [titleLbl setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
                titleLbl.lineBreakMode = NSLineBreakByWordWrapping;
                titleLbl.numberOfLines = 0;
                [titleLbl setTextColor:AppTextColor];
                [contentView addSubview:titleLbl];
                
                UILabel * nicknameLbl = [[[UILabel alloc]init]autorelease];
                nicknameLbl.backgroundColor = clearcolor;
                [nicknameLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
                nicknameLbl.lineBreakMode = NSLineBreakByWordWrapping;
                nicknameLbl.numberOfLines = 0;
                [nicknameLbl setTextColor:AppTextColor];
                [contentView addSubview:nicknameLbl];
                
                UILabel * fullnameLbl = [[[UILabel alloc]init]autorelease];
                fullnameLbl.backgroundColor = clearcolor;
                [fullnameLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
                fullnameLbl.lineBreakMode = NSLineBreakByWordWrapping;
                fullnameLbl.numberOfLines = 0;
                [fullnameLbl setTextColor:filterHeadercolor];
                [contentView addSubview:fullnameLbl];
                
                UILabel * address1Lbl = [[[UILabel alloc]init]autorelease];
                address1Lbl.backgroundColor = clearcolor;
                [address1Lbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
                address1Lbl.lineBreakMode = NSLineBreakByWordWrapping;
                address1Lbl.numberOfLines = 0;
                [address1Lbl setTextColor:filterHeadercolor];
                [contentView addSubview:address1Lbl];
                
               
                
                UILabel * countryLbl = [[[UILabel alloc]init]autorelease];
                countryLbl.backgroundColor = clearcolor;
                [countryLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
                countryLbl.lineBreakMode = NSLineBreakByWordWrapping;
                countryLbl.numberOfLines = 0;
                [countryLbl setTextColor:filterHeadercolor];
                [contentView addSubview:countryLbl];
                
                UILabel * phonenoLbl = [[[UILabel alloc]init]autorelease];
                phonenoLbl.backgroundColor = clearcolor;
                [phonenoLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
                phonenoLbl.lineBreakMode = NSLineBreakByWordWrapping;
                phonenoLbl.numberOfLines = 0;
                [phonenoLbl setTextColor:filterHeadercolor];
                [contentView addSubview:phonenoLbl];
                
                [titleLbl setText:[delegate.languageDict objectForKey:@"pickup"]];
                
                [nicknameLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_full_name"]];
                [fullnameLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point_operator"]];
                [address1Lbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_point"]];
               
                [countryLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_country"]];
                [phonenoLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"pickup_phone"]];
                
                CGSize titleLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:titleLbl.text font:[UIFont fontWithName:appFontBold size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:nicknameLbl.text font:[UIFont fontWithName:appFontBold size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:fullnameLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:address1Lbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
               
                
                
                CGSize countryLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:countryLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:phonenoLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                
                [titleLbl setFrame:CGRectMake(20,210,delegate.windowWidth-40,titleLblSuggestedSize.height+5)];
                
                [nicknameLbl setFrame:CGRectMake(20,titleLbl.frame.origin.y+titleLbl.frame.size.height+2,delegate.windowWidth-40,nicknameLblSuggestedSize.height)];
                
                [fullnameLbl setFrame:CGRectMake(20,nicknameLbl.frame.origin.y+nicknameLbl.frame.size.height+2,delegate.windowWidth-40,fullnameLblSuggestedSize.height)];
                [address1Lbl setFrame:CGRectMake(20,fullnameLbl.frame.origin.y+fullnameLbl.frame.size.height+2,delegate.windowWidth-40,address1LblSuggestedSize.height)];
                [countryLbl setFrame:CGRectMake(20,address1Lbl.frame.origin.y+address1Lbl.frame.size.height+2,delegate.windowWidth-40,countryLblSuggestedSize.height)];
                [phonenoLbl setFrame:CGRectMake(20,countryLbl.frame.origin.y+countryLbl.frame.size.height+2,delegate.windowWidth-40,phonenoLblSuggestedSize.height)];
                
                if([delegate.languageSelected isEqualToString:@"Arabic"]){
                    [nicknameLbl setTextAlignment:NSTextAlignmentRight];
                    [fullnameLbl setTextAlignment:NSTextAlignmentRight];
                    [address1Lbl setTextAlignment:NSTextAlignmentRight];
                    [countryLbl setTextAlignment:NSTextAlignmentRight];
                    [phonenoLbl setTextAlignment:NSTextAlignmentRight];
                }
                [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, phonenoLbl.frame.origin.y+phonenoLbl.frame.size.height+3)];
            
            
            }else{
            
            
                UILabel * titleLbl = [[[UILabel alloc]init]autorelease];
                titleLbl.backgroundColor = clearcolor;
                [titleLbl setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
                titleLbl.lineBreakMode = NSLineBreakByWordWrapping;
                titleLbl.numberOfLines = 0;
                [titleLbl setTextColor:AppTextColor];
                [contentView addSubview:titleLbl];
            
            UILabel * nicknameLbl = [[[UILabel alloc]init]autorelease];
            nicknameLbl.backgroundColor = clearcolor;
            [nicknameLbl setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
            nicknameLbl.lineBreakMode = NSLineBreakByWordWrapping;
            nicknameLbl.numberOfLines = 0;
            [nicknameLbl setTextColor:AppTextColor];
            [contentView addSubview:nicknameLbl];
            
            UILabel * fullnameLbl = [[[UILabel alloc]init]autorelease];
            fullnameLbl.backgroundColor = clearcolor;
            [fullnameLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            fullnameLbl.lineBreakMode = NSLineBreakByWordWrapping;
            fullnameLbl.numberOfLines = 0;
            [fullnameLbl setTextColor:filterHeadercolor];
            [contentView addSubview:fullnameLbl];
            
            UILabel * address1Lbl = [[[UILabel alloc]init]autorelease];
            address1Lbl.backgroundColor = clearcolor;
            [address1Lbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            address1Lbl.lineBreakMode = NSLineBreakByWordWrapping;
            address1Lbl.numberOfLines = 0;
            [address1Lbl setTextColor:filterHeadercolor];
            [contentView addSubview:address1Lbl];
            
            UILabel * address2Lbl = [[[UILabel alloc]init]autorelease];
            address2Lbl.backgroundColor = clearcolor;
            [address2Lbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            address2Lbl.lineBreakMode = NSLineBreakByWordWrapping;
            address2Lbl.numberOfLines = 0;
            [address2Lbl setTextColor:filterHeadercolor];
            [contentView addSubview:address2Lbl];
            
            UILabel * cityLbl = [[[UILabel alloc]init]autorelease];
            cityLbl.backgroundColor = clearcolor;
            [cityLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            cityLbl.lineBreakMode = NSLineBreakByWordWrapping;
            cityLbl.numberOfLines = 0;
            [cityLbl setTextColor:filterHeadercolor];
            [contentView addSubview:cityLbl];
            
            UILabel * stateLbl = [[[UILabel alloc]init]autorelease];
            stateLbl.backgroundColor = clearcolor;
            [stateLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            stateLbl.lineBreakMode = NSLineBreakByWordWrapping;
            stateLbl.numberOfLines = 0;
            [stateLbl setTextColor:filterHeadercolor];
            [contentView addSubview:stateLbl];
            
            UILabel * countryLbl = [[[UILabel alloc]init]autorelease];
            countryLbl.backgroundColor = clearcolor;
            [countryLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            countryLbl.lineBreakMode = NSLineBreakByWordWrapping;
            countryLbl.numberOfLines = 0;
            [countryLbl setTextColor:filterHeadercolor];
            [contentView addSubview:countryLbl];
                
            UILabel * postalLbl = [[[UILabel alloc]init]autorelease];
            postalLbl.backgroundColor = clearcolor;
            [postalLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            postalLbl.lineBreakMode = NSLineBreakByWordWrapping;
            postalLbl.numberOfLines = 0;
            [postalLbl setTextColor:filterHeadercolor];
            [contentView addSubview:postalLbl];
            
            UILabel * phonenoLbl = [[[UILabel alloc]init]autorelease];
            phonenoLbl.backgroundColor = clearcolor;
            [phonenoLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
            phonenoLbl.lineBreakMode = NSLineBreakByWordWrapping;
            phonenoLbl.numberOfLines = 0;
            [phonenoLbl setTextColor:filterHeadercolor];
            [contentView addSubview:phonenoLbl];
            
            [titleLbl setText:[delegate.languageDict objectForKey:@"address"]];
                
            [nicknameLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"nickname"]];
            [fullnameLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"name"]];
            [address1Lbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"address1"]];
            [address2Lbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"address2"]];
            [cityLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"city"]];
            [stateLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"state"]];
            [countryLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"country"]];
            [postalLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"zipcode"]];
            [phonenoLbl setText:[[[orderDetailArray objectAtIndex:0] objectForKey:@"shippingaddress"] objectForKey:@"phone"]];
                
                
                CGSize titleLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:titleLbl.text font:[UIFont fontWithName:appFontBold size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                
            CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:nicknameLbl.text font:[UIFont fontWithName:appFontBold size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:fullnameLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:address1Lbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize address2LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize: address2Lbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:cityLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
           CGSize stateLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:stateLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize countryLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:countryLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            CGSize postalLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:countryLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
                
            CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:phonenoLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
            
                [titleLbl setFrame:CGRectMake(20,210,delegate.windowWidth-40,titleLblSuggestedSize.height+5)];
                
            [nicknameLbl setFrame:CGRectMake(20,titleLbl.frame.origin.y+titleLbl.frame.size.height+2,delegate.windowWidth-40,nicknameLblSuggestedSize.height)];
            [fullnameLbl setFrame:CGRectMake(20,titleLbl.frame.origin.y+titleLbl.frame.size.height+2,delegate.windowWidth-40,fullnameLblSuggestedSize.height)];
            [address1Lbl setFrame:CGRectMake(20,fullnameLbl.frame.origin.y+fullnameLbl.frame.size.height+2,delegate.windowWidth-40,address1LblSuggestedSize.height)];
//            if(address2Lbl.text.length!=0){
//                [address2Lbl setFrame:CGRectMake(20,address1Lbl.frame.origin.y+address1Lbl.frame.size.height+2,delegate.windowWidth-40,address2LblSuggestedSize.height)];
//            }else{
//                [address2Lbl setFrame:CGRectMake(20,address1Lbl.frame.origin.y+address1Lbl.frame.size.height+2,delegate.windowWidth-40,0)];
//            }
            [cityLbl setFrame:CGRectMake(20,address1Lbl.frame.origin.y+address1Lbl.frame.size.height+2,delegate.windowWidth-40,cityLblSuggestedSize.height)];
           // [stateLbl setFrame:CGRectMake(20,cityLbl.frame.origin.y+cityLbl.frame.size.height+2,delegate.windowWidth-40,stateLblSuggestedSize.height)];
            [countryLbl setFrame:CGRectMake(20,cityLbl.frame.origin.y+cityLbl.frame.size.height+2,delegate.windowWidth-40,countryLblSuggestedSize.height)];
            [postalLbl setFrame:CGRectMake(20,countryLbl.frame.origin.y+countryLbl.frame.size.height+2,delegate.windowWidth-40,postalLblSuggestedSize.height)];
                
            [phonenoLbl setFrame:CGRectMake(20,postalLbl.frame.origin.y+postalLbl.frame.size.height+2,delegate.windowWidth-40,phonenoLblSuggestedSize.height)];
                
            [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, phonenoLbl.frame.origin.y+phonenoLbl.frame.size.height+8)];
                
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                [deliveradrsLbl setTextAlignment:NSTextAlignmentRight];
                [nicknameLbl setTextAlignment:NSTextAlignmentRight];
                [fullnameLbl setTextAlignment:NSTextAlignmentRight];
                [address1Lbl setTextAlignment:NSTextAlignmentRight];
                [address2Lbl setTextAlignment:NSTextAlignmentRight];
                [cityLbl setTextAlignment:NSTextAlignmentRight];
                [stateLbl setTextAlignment:NSTextAlignmentRight];
                [countryLbl setTextAlignment:NSTextAlignmentRight];
                [phonenoLbl setTextAlignment:NSTextAlignmentRight];
            }
            }
        }
    }else{
        
        
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, 230)];
        
        UIView *lineview = [[[UIView alloc] init] autorelease];
        [lineview setBackgroundColor:BackGroundColor];
        [lineview setFrame:CGRectMake(20, 50, delegate.windowWidth-40, 2)];
        [contentView addSubview:lineview];
        
        UILabel * pricedetlabel = [[[UILabel alloc] init] autorelease];
        [pricedetlabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"pricedetails"]]];
        [pricedetlabel setFont:[UIFont fontWithName:appFontRegular size:12]];
        [pricedetlabel setTextColor:filterHeadercolor];
        [pricedetlabel setFrame:CGRectMake(20, 50, delegate.windowWidth-40, 50)];
        [contentView addSubview:pricedetlabel];
        
        UILabel * pricelabel = [[[UILabel alloc] init] autorelease];
        [pricelabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"price"]]];
        [pricelabel setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
        [pricelabel setTextColor:headercolor];
        [pricelabel setFrame:CGRectMake(20, 80, delegate.windowWidth-40, 50)];
        [contentView addSubview:pricelabel];
        
        UILabel * priceamtlabel = [[[UILabel alloc] init] autorelease];
        [priceamtlabel setText:[NSString stringWithFormat:@"%@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"price"] doubleValue]]];
        [priceamtlabel setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
        [priceamtlabel setTextAlignment:NSTextAlignmentRight];
        [priceamtlabel setTextColor:headercolor];
        [priceamtlabel setFrame:CGRectMake(20, 80, delegate.windowWidth-40, 50)];
        [contentView addSubview:priceamtlabel];
        
//        UIView *lineview = [[[UIView alloc] init] autorelease];
//        [lineview setBackgroundColor:BackGroundColor];
//        [lineview setFrame:CGRectMake(20, 50, delegate.windowWidth-40, 1)];
//        [contentView addSubview:lineview];
        
        UILabel * shippinglabel = [[[UILabel alloc] init] autorelease];
        [shippinglabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"shippingfee"]]];
        [shippinglabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [shippinglabel setTextColor:headercolor];
        [shippinglabel setFrame:CGRectMake(20, 110, delegate.windowWidth-40, 50)];
        [contentView addSubview:shippinglabel];
        
        UILabel * shippingamtlabel = [[[UILabel alloc] init] autorelease];
        [shippingamtlabel setText:[NSString stringWithFormat:@"%@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"shipping_cost"] doubleValue]]];
        [shippingamtlabel setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [shippingamtlabel setTextAlignment:NSTextAlignmentRight];
        [shippingamtlabel setTextColor:headercolor];
        [shippingamtlabel setFrame:CGRectMake(20, 110, delegate.windowWidth-40, 50)];
        [contentView addSubview:shippingamtlabel];
        
//        UIView *lineviewone = [[[UIView alloc] init] autorelease];
//        [lineviewone setBackgroundColor:BackGroundColor];
//        [lineviewone setFrame:CGRectMake(20, 80, delegate.windowWidth-40, 1)];
//        [contentView addSubview:lineviewone];
//
        UILabel * sellercommissLbl = [[[UILabel alloc] init] autorelease];
        [sellercommissLbl setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"seller_commission"]]];
        [sellercommissLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [sellercommissLbl setTextColor:headercolor];
        [sellercommissLbl setFrame:CGRectMake(20, 140, delegate.windowWidth-40, 50)];
        [contentView addSubview:sellercommissLbl];
        
        UILabel * sellercommission = [[[UILabel alloc] init] autorelease];
        [sellercommission setText:[NSString stringWithFormat:@"- %@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"seller_commission_price"] doubleValue]]];
        [sellercommission setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        [sellercommission setTextAlignment:NSTextAlignmentRight];
        [sellercommission setTextColor:headercolor];
        [sellercommission setFrame:CGRectMake(20, 140, delegate.windowWidth-40, 50)];
        [contentView addSubview:sellercommission];
        
//        UIView *lineviewtwo = [[[UIView alloc] init] autorelease];
//        [lineviewtwo setBackgroundColor:BackGroundColor];
//        [lineviewtwo setFrame:CGRectMake(20, 180, delegate.windowWidth-40, 1)];
//        [contentView addSubview:lineviewtwo];
        
        
        
        UILabel * ordertotlabel = [[[UILabel alloc] init] autorelease];
        [ordertotlabel setText:[NSString stringWithFormat:@"%@",[delegate.languageDict objectForKey:@"ordertotal"]]];
        [ordertotlabel setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
        [ordertotlabel setTextColor:headercolor];
        [ordertotlabel setFrame:CGRectMake(20, 180, delegate.windowWidth-40, 50)];
        [contentView addSubview:ordertotlabel];
        
        UILabel * ordertotamtlabel = [[[UILabel alloc] init] autorelease];
       // [ordertotamtlabel setText:[NSString stringWithFormat:@"%@ %.2f",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],[[[orderDetailArray objectAtIndex:0] objectForKey:@"price"] doubleValue]]];
        [ordertotamtlabel setFont:[UIFont fontWithName:appFontBold size:delegate.normalText]];
        [ordertotamtlabel setTextAlignment:NSTextAlignmentRight];
        [ordertotamtlabel setTextColor:headercolor];
        [ordertotamtlabel setFrame:CGRectMake(20, 180, delegate.windowWidth-40, 50)];
        [contentView addSubview:ordertotamtlabel];
        
        NSNumber *a = [[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"shipping_cost"];
        NSString *a1 = [NSString stringWithFormat:@"%@",a];
        NSNumber *p = [[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"price"];
        NSString *p3 = [NSString stringWithFormat:@"%@",p];
        NSNumber *b = [[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"seller_commission_price"];
        NSString *b1 = [NSString stringWithFormat:@"%@",b];
        
        
        NSString *p1 ;
        if (delegate.offerPayment)
        {
            p1 = delegate.offer_price;
        }
        else
        {
           p1= [NSString stringWithFormat:@"%@",p];
        }
        NSString *p2 = [p1 stringByReplacingOccurrencesOfString:@
                        "," withString:@""];
        
        double c = [a1 doubleValue] + [p2 doubleValue];
        double totalvalue = c - [b1 doubleValue];
        
        NSLog(@"%.02f",c);
        
        NSString * ordertotal = [NSString stringWithFormat:@"%.02f",totalvalue];
        
        [ordertotamtlabel setText:[NSString stringWithFormat:@"%@ %@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"cSymbol"],ordertotal]];

        
        UIView *lineviewthree = [[[UIView alloc] init] autorelease];
        [lineviewthree  setBackgroundColor:BackGroundColor];
        [lineviewthree setFrame:CGRectMake(20, 180, delegate.windowWidth-40, 1)];
        [contentView addSubview:lineviewthree];
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [pricedetlabel setTextAlignment:NSTextAlignmentRight];
            [pricelabel setTextAlignment:NSTextAlignmentRight];
            [priceamtlabel setTextAlignment:NSTextAlignmentLeft];
            [shippinglabel setTextAlignment:NSTextAlignmentRight];
            [shippingamtlabel setTextAlignment:NSTextAlignmentLeft];
            [ordertotlabel setTextAlignment:NSTextAlignmentRight];
            [ordertotamtlabel setTextAlignment:NSTextAlignmentLeft];
        }

    }
    [cell.contentView setBackgroundColor:BackGroundColor];
    [cell.contentView addSubview:contentView];
    
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
}

#pragma  mark - Repromote product

- (IBAction)chatBtnTapped:(id)sender {
    [delegate.receiverdataArray replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"buyer_id"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"buyer_username"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"buyer_img"]]];
    [delegate.receiverdataArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"message"]];
    [delegate.receiverdataArray replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%@",[[[orderDetailArray objectAtIndex:0] objectForKey:@"orderitems"] objectForKey:@"buyer_name"]]];
    
    MessageDetailPage * messageDetailPageObj = [[MessageDetailPage alloc]initWithNibName:@"MessageDetailPage" bundle:nil];
    //    [messageDetailPageObj setMessagedelegate:self];
    [messageDetailPageObj getChatId:delegate.receiverdataArray index:0 pageFrom:@"order"];
    [self.navigationController pushViewController:messageDetailPageObj animated:YES];
    [messageDetailPageObj release];
}

-(void)loadorderDetailValues:(NSMutableArray*)orderArray :(NSString*)order_type
{
    type=order_type;
    orderDetailArray = [[NSMutableArray alloc] init];
    [orderDetailArray addObject:orderArray];
    NSLog(@"orderDetailArray:%@",orderDetailArray);
}

#pragma  mark - ParsingFunction

-(void)orderstatus:(NSString *)api_username api_password:(NSString *)api_password orderid:(NSString *)orderid chstatus:(NSString *)chstatus subject:(NSString *)subject message:(NSString *)message id:(NSString *)id shippingdate:(NSString *)shippingdate couriername:(NSString *)couriername courierservice:(NSString *)courierservice trackid:(NSString *)trackid notes:(NSString *)notes {
    NSLog(@"api_username :%@ api_password :%@ orderid :%@ chstatus :%@ subject :%@ message :%@ id :%@ shippingdate :%@ couriername :%@ courierservice :%@ trackid :%@ notes:%@ ",api_username ,api_password ,orderid ,chstatus ,subject ,message ,id ,shippingdate ,couriername ,courierservice ,trackid ,notes);

    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@orderstatus",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&orderid=%@&chstatus=%@&subject=%@&message=%@&id=%@&shippingdate=%@&couriername=%@&courierservice=%@&trackid=%@&notes=%@",restAuth,orderid,chstatus,subject,message,id,shippingdate,couriername,courierservice,trackid,notes];
        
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
                NSString *message = nil;
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    //add
                    [[orderDetailArray objectAtIndex:0] setObject:status forKey:@"status"];
                    
                    if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"cancelled"]){
                        [[orderDetailArray objectAtIndex:0] setObject:@"cancelled" forKey:@"status"];
                        message=[delegate.languageDict objectForKey:@"status_changed_to_cancelled"];
                    }
                    else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"pending"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"processing"]){
                        if([status isEqualToString: @"processing"]){
                            [[orderDetailArray objectAtIndex:0] setObject:@"processing" forKey:@"status"];
                            message=[delegate.languageDict objectForKey:@"status_changed_to_processing"];
                        }
                    }
                    else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"paid"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"delivered"] || [[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"claimed"]){
                        message=[responseDictionary objectForKey:@"result"];
                        
                    }
                    else if([[[orderDetailArray objectAtIndex:0] objectForKey:@"status"] isEqualToString:@"shipped"]){
                        if( [status isEqualToString: @"claim"])
                        {
                            [[orderDetailArray objectAtIndex:0] setObject:@"claimed" forKey:@"status"];
                        }
                        message=[delegate.languageDict objectForKey:@"status_changed_to_claimed"];
                        
                    }
                    dispatch_async(dispatch_get_main_queue(), ^{

                        if([_bankcheck isEqualToString:@"Account added"]){
                        }else{
                            UIAlertController * alert = [UIAlertController
                                                         alertControllerWithTitle:[delegate.languageDict objectForKey:@"success"]
                                                         message:message
                                                         preferredStyle:UIAlertControllerStyleAlert];
                            
                            UIAlertAction* yesButton = [UIAlertAction
                                                        actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                        style:UIAlertActionStyleDefault
                                                        handler:^(UIAlertAction * action) {
                                                        }];
                            [alert addAction:yesButton];
                            [self presentViewController:alert animated:YES completion:nil];

                        }
                        [self stopLoading];
                        [orderDetailTableview reloadData];
                        [backBtn setEnabled:YES];
                        });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                    [orderDetailTableview reloadData];
                        [self stopLoading];
                    [backBtn setEnabled:YES];
                    });
                }
            }
        }];
        [dataTask resume];
}





#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}
-(NSString *) changeMonth : (NSString *) date
{
    NSString * replacemnth=@"";
    replacemnth=[date stringByReplacingOccurrencesOfString:[date substringToIndex:3] withString:[delegate.languageDict objectForKey:[date substringToIndex:3]]];
    return replacemnth;
}
- (void)dealloc {
    [MainView release];
    [orderDetailTableview release];
    [footerView release];
    [chatsellerBtn release];
    [super dealloc];
}
@end
