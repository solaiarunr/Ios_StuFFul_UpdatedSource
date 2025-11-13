//
//  ShowAddress.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 15/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "ShowAddress.h"
#import "AddEditAddress.h"
#import "AddressScrollPage.h"
#import "AddPickupAddress.h"


@interface ShowAddress ()
#define opwhitecolor [UIColor colorWithRed:255.0/255.0 green:255.0/255.0 blue:255.0/255.0 alpha:0.9]

@end

@implementation ShowAddress



- (void)viewDidLoad {
    [super viewDidLoad];
    //Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    showAddressArray = [[NSMutableArray alloc] initWithCapacity:0];
    showdefaultAddressArray = [[NSMutableArray alloc] initWithCapacity:0];

    UILabel *viewlabel = [[UILabel alloc] init];
    [viewlabel setFrame:CGRectMake(0, 0,delegate.windowWidth, 1)];
    [viewlabel setBackgroundColor:lineviewColor];
    [footerView addSubview:viewlabel];
    
    

    //Properties
    [mainView setBackgroundColor:BackGroundColor];
    [mainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-66)];
    [addressTableView setFrame:CGRectMake(0, 0, delegate.windowWidth, mainView.frame.size.height-55)];
    [addressTableView setBackgroundColor:BackGroundClearColor];
    addEditFlag=NO;
    [addAddressBtn.titleLabel setFont:ButtonFont];
    [addAddressBtn.layer setCornerRadius:3];
    [addAddressBtn.layer setMasksToBounds:YES];
    [addAddressBtn setTitle:[delegate.languageDict objectForKey:@"addaddress"] forState:UIControlStateNormal];
    [addAddressBtn setBackgroundColor:AppThemeColor];
    
//    self->demo = [[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"];
//    self->demo = [_delegates.address];
    
    

    //Function call
    [self barButtonFunction];
//    [self loadLocalData];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
    [self noItemFindFunction];
    [self apigetShippingAddress:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@""];
    if (is_iPhoneX) {
        footerView.frame = CGRectMake(0, delegate.windowHeight-160, delegate.windowWidth, 80);
        addAddressBtn.frame = CGRectMake(10, 10, delegate.windowWidth-20, 40);
        [addressTableView setFrame:CGRectMake(0, 0, delegate.windowWidth, mainView.frame.size.height-95)];
        [mainView addSubview:footerView];
    }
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
-(void)viewWillAppear:(BOOL)animated{
    [self viewAppearance];
    morePopupEnabled = false;
    [self setNeedsStatusBarAppearanceUpdate];

    if(addEditFlag){
        addEditFlag=NO;
        [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
        [self apigetShippingAddress:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@""];
    }

    [addressTableView reloadData];
    [super viewWillAppear:YES];
}

#pragma mark - appearance

- (void) viewAppearance
{
    [self.tabBarController.tabBar setHidden:YES];
    [self.navigationController setNavigationBarHidden:NO];
//    [delegate tabbarFrameHide];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.view setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+100)];
}

#pragma mark - barButtonFunctions
-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor whiteColor]];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    CALayer *bottomBorder = [CALayer layer];

          bottomBorder.frame = CGRectMake(-10.0f, 43.0f, leftNaviNaviButtonView.frame.size.width, 1.0f);

          bottomBorder.backgroundColor = navbor.CGColor;
            [leftNaviNaviButtonView.layer addSublayer:bottomBorder];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -16;
    }
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"my_address"]];
    [titleLabel setTextColor:[UIColor blackColor]];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.titleSize]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark goto previous page

-(void)backBtnTapped
{
    [self.navigationController popViewControllerAnimated:YES];
}
#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth-15)/2, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}

-(void) startLoading
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [delegate.window setUserInteractionEnabled:NO];
}

-(void) stopLoading
{
    [delegate.window setUserInteractionEnabled:YES];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}

#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
    loadingErrorViewBG = [[UIView alloc]init];
    loadingErrorViewBG.frame = CGRectMake(0, 100, delegate.windowWidth, delegate.windowHeight-200);
    [loadingErrorViewBG setBackgroundColor:[UIColor clearColor]];
    [loadingErrorViewBG setHidden:YES];
    
    UIImageView *loadingErrorImageView = [[UIImageView alloc]init];
    loadingErrorImageView.frame = CGRectMake(delegate.windowWidth/2-100, (loadingErrorViewBG.frame.size.height/2-105), 200, 150);
    [loadingErrorImageView setBackgroundColor:[UIColor clearColor]];
    [loadingErrorImageView setContentMode:UIViewContentModeScaleAspectFit];
    [loadingErrorImageView setImage:[UIImage imageNamed:@"noItemImg.png"]];
    [loadingErrorViewBG addSubview:loadingErrorImageView];
    
    UILabel * sorryTextLabel = [[[UILabel alloc]init]autorelease];
    [sorryTextLabel setText:[delegate.languageDict objectForKey:@"sorry"]];
    [sorryTextLabel setTextColor:NoItemFindColor];
    [sorryTextLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:sorryTextLabel];
    sorryTextLabel.frame = CGRectMake(delegate.windowWidth/2-100,loadingErrorImageView.frame.size.height+loadingErrorImageView.frame.origin.y, 200,30);
    [sorryTextLabel setTextAlignment:NSTextAlignmentCenter];
    
    UILabel * noItemFindLabel = [[[UILabel alloc]init]autorelease];
    [noItemFindLabel setText:@"you have not added any shipping address yet"];
    [noItemFindLabel setTextColor:NoItemFindColor];
    noItemFindLabel.numberOfLines=0;
    noItemFindLabel.lineBreakMode=NSLineBreakByWordWrapping;
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,50);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [addressTableView addSubview:loadingErrorViewBG];
}


#pragma mark  show and hide noitemfound

-(void)checkIfhavsData
{
    if ([showAddressArray count] == 0 && [showdefaultAddressArray count]==0)
    {
        _isFirst = TRUE;
        [loadingErrorViewBG setHidden:NO];
        [addressTableView setHidden:NO];
        [addressTableView setBackgroundColor:[UIColor clearColor]];
    }
    else
    {
        _isFirst = FALSE;
        [loadingErrorViewBG setHidden:YES];
        [addressTableView setHidden:NO];
    }
}

#pragma mark - Data parsing

//Load local data
- (void) loadLocalData{
    NSString *filePath = [[NSBundle mainBundle] pathForResource:@"address" ofType:@"json"];
    NSData *jsonData = [NSData dataWithContentsOfFile:filePath];
    NSMutableDictionary *dict = [NSJSONSerialization JSONObjectWithData:jsonData options:kNilOptions error:nil];
    NSLog(@"dict:%@",dict);
    NSLog(@"dict:%@",[dict objectForKey:@"status"]);
    [showAddressArray removeAllObjects];
    [showdefaultAddressArray removeAllObjects];
    
    if ([[[dict objectForKey:@"status"] uppercaseString] isEqualToString:@"TRUE"])
    {
        dict = [delegate.defensiveClassObj addressParsing:[NSJSONSerialization JSONObjectWithData:jsonData options:kNilOptions error:nil]];
        NSLog(@"dict:%@",dict);
    }else if([[dict objectForKey:@"status"]isEqualToString:@"error"]){
        [HSUtility adminDisable];
    }

    
    if([[[dict objectForKey:@"status"] uppercaseString] isEqualToString:@"TRUE"]){
        for(int i=0;i<[[dict objectForKey:@"address"] count];i++){
            if([[[[[dict objectForKey:@"address"] objectAtIndex:i] objectForKey:@"default"] uppercaseString] isEqualToString:@"TRUE"]){
                [showdefaultAddressArray addObject:[[dict objectForKey:@"address"] objectAtIndex:i]];
            }else{
                [showAddressArray addObject:[[dict objectForKey:@"address"] objectAtIndex:i]];
            }
        }
        NSLog(@"showdefaultAddressArray:%@",showdefaultAddressArray);
        NSLog(@"showAddressArray:%@",showAddressArray);
        [addressTableView reloadData];
    }
}




#pragma mark - TableViewDataSource
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 2;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSMutableArray * tempArray ;
    if(indexPath.section==0){
        tempArray = [showdefaultAddressArray mutableCopy];
    }else{
        tempArray = [showAddressArray mutableCopy];
    }
    NSLog(@"tempArray - %ld :%@ ",(long)indexPath.section,[[tempArray objectAtIndex:indexPath.row] objectForKey:@"type"]);
    
    NSLog(@"FULLNAME - %ld :%@ ",(long)indexPath.section,[[tempArray objectAtIndex:indexPath.row] objectForKey:@"pickup_full_name"]);
    
    if ([[[tempArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqual: @"pickup"]){
        
        CGSize titleLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"type"] font:[UIFont fontWithName:appFontBold size:delegate.titleSize] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        
        CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"pickup_full_name"] font:[UIFont fontWithName:appFontBold size:delegate.titleSize] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"pickup_point_operator"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"pickup_point"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"pickup_country"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
     CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"pickup_phone"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        

        CGFloat height =  nicknameLblSuggestedSize.height
        + fullnameLblSuggestedSize.height
        + address1LblSuggestedSize.height
        + cityLblSuggestedSize.height
        + titleLblSuggestedSize.height
        + phonenoLblSuggestedSize.height+40;
        //if([[[tempArray objectAtIndex:indexPath.row] objectForKey:@"address2"] length]!=0){
//            return height+10;
//        }else{
        
            return height;
       // }
    } else {
        
        CGSize titleLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[delegate.languageDict valueForKey:@"address"] font:[UIFont fontWithName:appFontBold size:delegate.titleSize] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        
        CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"name"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"address1"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        
        CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"city"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
      
        CGSize countryLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"country"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize postalLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"zipcode"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"phone"] font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        

        CGFloat height = titleLblSuggestedSize.height
        + fullnameLblSuggestedSize.height
        + address1LblSuggestedSize.height
        + cityLblSuggestedSize.height
        + countryLblSuggestedSize.height
        + postalLblSuggestedSize.height
        + phonenoLblSuggestedSize.height+60;
        
//        if([[[tempArray objectAtIndex:indexPath.row] objectForKey:@"address2"] length]!=0){
//            return height;
//        }else{
//            return height;
//        }
        return height;
    }
       
    

}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(section==0){
      return  [showdefaultAddressArray count];
    }else if(section==1){
       return [showAddressArray count];
    }
    return [showAddressArray count];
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
    
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    
    UIView * contentView = [[[UIView alloc] init] autorelease];
    [contentView setBackgroundColor:whitecolor];
    
    UIButton * moreBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [moreBtn setFrame:CGRectMake(delegate.windowWidth-50,20,40,40)];
    [moreBtn setTag:1+indexPath.row+(indexPath.section*100)];
    [moreBtn addTarget:self action:@selector(MoreBtnPopupNew:) forControlEvents:UIControlEventTouchUpInside];
    [moreBtn setImage:[UIImage imageNamed:@"option_black.png"] forState:UIControlStateNormal];
    [moreBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    moreBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 15, 10, 5);
    [contentView addSubview:moreBtn];
    
    NSMutableArray * tempArray ;
    if(indexPath.section==0){
        tempArray = [showdefaultAddressArray mutableCopy];
    }else{
        tempArray = [showAddressArray mutableCopy];
    }
    
    if ([[[tempArray objectAtIndex:indexPath.row] objectForKey:@"type"] isEqual: @"pickup"]){
        
        UILabel * titleLbl = [[[UILabel alloc]init]autorelease];
        titleLbl.backgroundColor = clearcolor;
        [titleLbl setFont:[UIFont fontWithName:appFontBold size:delegate.headingSize]];
        titleLbl.lineBreakMode = NSLineBreakByWordWrapping;
        titleLbl.numberOfLines = 0;
        [titleLbl setTextColor:AppTextColor];
        [contentView addSubview:titleLbl];
        
        
        UILabel * nameLbl = [[[UILabel alloc]init]autorelease];
        nameLbl.backgroundColor = clearcolor;
        [nameLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        nameLbl.lineBreakMode = NSLineBreakByWordWrapping;
        nameLbl.numberOfLines = 0;
        [nameLbl setTextColor:AppTextColor];
        [contentView addSubview:nameLbl];
        
        UILabel * PickuppointoperatoeLbl = [[[UILabel alloc]init]autorelease];
        PickuppointoperatoeLbl.backgroundColor = clearcolor;
        [PickuppointoperatoeLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        PickuppointoperatoeLbl.lineBreakMode = NSLineBreakByWordWrapping;
        PickuppointoperatoeLbl.numberOfLines = 0;
        [PickuppointoperatoeLbl setTextColor:SecondaryTextColor];
        [contentView addSubview:PickuppointoperatoeLbl];
        
        UILabel * PickuppointLbl = [[[UILabel alloc]init]autorelease];
        PickuppointLbl.backgroundColor = clearcolor;
        [PickuppointLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        PickuppointLbl.lineBreakMode = NSLineBreakByWordWrapping;
        PickuppointLbl.numberOfLines = 0;
        [PickuppointLbl setTextColor:SecondaryTextColor];
        [contentView addSubview:PickuppointLbl];
        
        UILabel * country = [[[UILabel alloc]init]autorelease];
        country.backgroundColor = clearcolor;
        [country setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        country.lineBreakMode = NSLineBreakByWordWrapping;
        country.numberOfLines = 0;
        [country setTextColor:SecondaryTextColor];
        [contentView addSubview:country];
        
        UILabel * phoneLbl = [[[UILabel alloc]init]autorelease];
        phoneLbl.backgroundColor = clearcolor;
        [phoneLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
        phoneLbl.lineBreakMode = NSLineBreakByWordWrapping;
        phoneLbl.numberOfLines = 0;
        [phoneLbl setTextColor:SecondaryTextColor];
        [contentView addSubview:phoneLbl];
        
      
        
        [titleLbl setText:[delegate.languageDict objectForKey:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"type"]]];
        [nameLbl setText:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"pickup_full_name"]];
        [PickuppointoperatoeLbl setText:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"pickup_point_operator"]];
        [PickuppointLbl setText:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"pickup_point"]];
        [country setText:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"pickup_country"]];
        [phoneLbl setText:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"pickup_phone"]];
     
        
        CGSize titleLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:titleLbl.text font:[UIFont fontWithName:appFontBold size:delegate.titleSize] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize nicknameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:nameLbl.text font:[UIFont fontWithName:appFontBold size:delegate.titleSize] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:PickuppointoperatoeLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:PickuppointLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:country.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        CGSize stateLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:phoneLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        
        [titleLbl setFrame:CGRectMake(10,10,delegate.windowWidth-50,titleLblSuggestedSize.height)];
        [nameLbl setFrame:CGRectMake(10,titleLbl.frame.origin.y+titleLbl.frame.size.height+2,delegate.windowWidth-50,nicknameLblSuggestedSize.height)];
        [PickuppointoperatoeLbl setFrame:CGRectMake(10,nameLbl.frame.origin.y+nameLbl.frame.size.height+2,delegate.windowWidth-50,fullnameLblSuggestedSize.height)];
        [PickuppointLbl setFrame:CGRectMake(10,PickuppointoperatoeLbl.frame.origin.y+PickuppointoperatoeLbl.frame.size.height+2,delegate.windowWidth-50,address1LblSuggestedSize.height+5)];
        [country setFrame:CGRectMake(10,PickuppointLbl.frame.origin.y+PickuppointLbl.frame.size.height+2,delegate.windowWidth-50,cityLblSuggestedSize.height)];
        [phoneLbl setFrame:CGRectMake(10,country.frame.origin.y+country.frame.size.height+2,delegate.windowWidth-50,stateLblSuggestedSize.height)];
       
        
        
        
        if([delegate.languageSelected isEqualToString:@"Arabic"]){
            [titleLbl setTextAlignment:NSTextAlignmentRight];
            [nameLbl setTextAlignment:NSTextAlignmentRight];
            [PickuppointoperatoeLbl setTextAlignment:NSTextAlignmentRight];
            [PickuppointLbl setTextAlignment:NSTextAlignmentRight];
            [country setTextAlignment:NSTextAlignmentRight];
            [phoneLbl setTextAlignment:NSTextAlignmentRight];
            
            [titleLbl setFrame:CGRectMake(40,10,delegate.windowWidth-50,nicknameLblSuggestedSize.height)];
            [nameLbl setFrame:CGRectMake(40,titleLbl.frame.origin.y+titleLbl.frame.size.height+8,delegate.windowWidth-50,titleLblSuggestedSize.height)];
            [PickuppointoperatoeLbl setFrame:CGRectMake(40,nameLbl.frame.origin.y+nameLbl.frame.size.height+2,delegate.windowWidth-50,fullnameLblSuggestedSize.height)];
            [PickuppointLbl setFrame:CGRectMake(40,PickuppointoperatoeLbl.frame.origin.y+PickuppointoperatoeLbl.frame.size.height+2,delegate.windowWidth-50,address1LblSuggestedSize.height)];
            [country setFrame:CGRectMake(40,10,delegate.windowWidth-50,nicknameLblSuggestedSize.height)];
            [phoneLbl setFrame:CGRectMake(40,country.frame.origin.y+country.frame.size.height+2,delegate.windowWidth-50,stateLblSuggestedSize.height)];
        }
        
        [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, phoneLbl.frame.origin.y+phoneLbl.frame.size.height+8)];

        [cell.contentView addSubview:contentView];
        [cell.contentView setBackgroundColor:clearcolor];
        [cell setBackgroundColor:clearcolor];
        
        
    } else {
        
    UILabel * titleLbl = [[[UILabel alloc]init]autorelease];
    titleLbl.backgroundColor = clearcolor;
    [titleLbl setFont:[UIFont fontWithName:appFontBold size:delegate.headingSize]];
    titleLbl.lineBreakMode = NSLineBreakByWordWrapping;
    titleLbl.numberOfLines = 0;
    [titleLbl setTextColor:AppTextColor];
    [contentView addSubview:titleLbl];
    
    
    UILabel * nicknameLbl = [[[UILabel alloc]init]autorelease];
    nicknameLbl.backgroundColor = clearcolor;
    [nicknameLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.headingSize]];
    nicknameLbl.lineBreakMode = NSLineBreakByWordWrapping;
    nicknameLbl.numberOfLines = 0;
    [nicknameLbl setTextColor:AppTextColor];
    [contentView addSubview:nicknameLbl];
    
    UILabel * fullnameLbl = [[[UILabel alloc]init]autorelease];
    fullnameLbl.backgroundColor = clearcolor;
    [fullnameLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    fullnameLbl.lineBreakMode = NSLineBreakByWordWrapping;
    fullnameLbl.numberOfLines = 0;
    [fullnameLbl setTextColor:SecondaryTextColor];
    [contentView addSubview:fullnameLbl];
    
    UILabel * address1Lbl = [[[UILabel alloc]init]autorelease];
    address1Lbl.backgroundColor = clearcolor;
    [address1Lbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    address1Lbl.lineBreakMode = NSLineBreakByWordWrapping;
    address1Lbl.numberOfLines = 0;
    [address1Lbl setTextColor:SecondaryTextColor];
    [contentView addSubview:address1Lbl];
    
    UILabel * address2Lbl = [[[UILabel alloc]init]autorelease];
    address2Lbl.backgroundColor = clearcolor;
    [address2Lbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    address2Lbl.lineBreakMode = NSLineBreakByWordWrapping;
    address2Lbl.numberOfLines = 0;
    [address2Lbl setTextColor:SecondaryTextColor];
    [contentView addSubview:address2Lbl];
    
    UILabel * cityLbl = [[[UILabel alloc]init]autorelease];
    cityLbl.backgroundColor = clearcolor;
    [cityLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    cityLbl.lineBreakMode = NSLineBreakByWordWrapping;
    cityLbl.numberOfLines = 0;
    [cityLbl setTextColor:SecondaryTextColor];
    [contentView addSubview:cityLbl];
    
    UILabel * stateLbl = [[[UILabel alloc]init]autorelease];
    stateLbl.backgroundColor = clearcolor;
    [stateLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    stateLbl.lineBreakMode = NSLineBreakByWordWrapping;
    stateLbl.numberOfLines = 0;
    [stateLbl setTextColor:SecondaryTextColor];
    [contentView addSubview:stateLbl];
    
    UILabel * countryLbl = [[[UILabel alloc]init]autorelease];
    countryLbl.backgroundColor = clearcolor;
    [countryLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    countryLbl.lineBreakMode = NSLineBreakByWordWrapping;
    countryLbl.numberOfLines = 0;
    [countryLbl setTextColor:SecondaryTextColor];
    [contentView addSubview:countryLbl];
    
    UILabel * postalLbl = [[[UILabel alloc]init]autorelease];
    postalLbl.backgroundColor = clearcolor;
    [postalLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    postalLbl.lineBreakMode = NSLineBreakByWordWrapping;
    postalLbl.numberOfLines = 0;
    [postalLbl setTextColor:SecondaryTextColor];
    [contentView addSubview:postalLbl];
        
        
    UILabel * phonenoLbl = [[[UILabel alloc]init]autorelease];
    phonenoLbl.backgroundColor = clearcolor;
    [phonenoLbl setFont:[UIFont fontWithName:appFontRegular size:delegate.normalText]];
    phonenoLbl.lineBreakMode = NSLineBreakByWordWrapping;
    phonenoLbl.numberOfLines = 0;
    [phonenoLbl setTextColor:SecondaryTextColor];
    [contentView addSubview:phonenoLbl];
    
    [titleLbl setText:[delegate.languageDict valueForKey:@"address"]];
 
    [fullnameLbl setText:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"full_name"]];
    [address1Lbl setText:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"address1"]];
  
    [cityLbl setText:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"city"]];
   
    [countryLbl setText:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"country"]];
    [postalLbl setText:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"zipcode"]];
    
    [phonenoLbl setText:[[tempArray objectAtIndex:indexPath.row] objectForKey:@"phone"]];
    
    CGSize titleLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:titleLbl.text font:[UIFont fontWithName:appFontBold size:delegate.titleSize] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
   
    CGSize fullnameLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:fullnameLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
    CGSize address1LblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:address1Lbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
    
    CGSize cityLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:cityLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
    
    CGSize countryLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:countryLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
    CGSize postalLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:postalLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
    CGSize phonenoLblSuggestedSize = [delegate.sizeMakeClass lableSuggetionSize:phonenoLbl.text font:[UIFont fontWithName:appFontRegular size:delegate.normalText] lableWidth:delegate.windowWidth-50 lableHeight:FLT_MAX];
        
    [titleLbl setFrame:CGRectMake(10,10,delegate.windowWidth-50,titleLblSuggestedSize.height+5)];
   
    [fullnameLbl setFrame:CGRectMake(10,titleLbl.frame.origin.y+titleLbl.frame.size.height+2,delegate.windowWidth-50,fullnameLblSuggestedSize.height)];
    [address1Lbl setFrame:CGRectMake(10,fullnameLbl.frame.origin.y+fullnameLbl.frame.size.height+2,delegate.windowWidth-50,address1LblSuggestedSize.height)];

    [cityLbl setFrame:CGRectMake(10,address1Lbl.frame.origin.y+address1Lbl.frame.size.height+2,delegate.windowWidth-50,cityLblSuggestedSize.height)];
  
    [countryLbl setFrame:CGRectMake(10,cityLbl.frame.origin.y+cityLbl.frame.size.height+2,delegate.windowWidth-50,countryLblSuggestedSize.height)];
    [postalLbl setFrame:CGRectMake(10,countryLbl.frame.origin.y+countryLbl.frame.size.height+2,delegate.windowWidth-50,postalLblSuggestedSize.height)];
    [phonenoLbl setFrame:CGRectMake(10,postalLbl.frame.origin.y+postalLbl.frame.size.height+2,delegate.windowWidth-50,phonenoLblSuggestedSize.height)];
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [titleLbl setTextAlignment:NSTextAlignmentRight];
      
        [fullnameLbl setTextAlignment:NSTextAlignmentRight];
        [address1Lbl setTextAlignment:NSTextAlignmentRight];
      
        [cityLbl setTextAlignment:NSTextAlignmentRight];
     
        [countryLbl setTextAlignment:NSTextAlignmentRight];
        [phonenoLbl setTextAlignment:NSTextAlignmentRight];
        [postalLbl setTextAlignment:NSTextAlignmentRight];
        [moreBtn setFrame:CGRectMake(0,20,40,40)];
        
        moreBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 5, 10, 15);
        [titleLbl setFrame:CGRectMake(40,10,delegate.windowWidth-50,titleLblSuggestedSize.height+5)];
      
        [fullnameLbl setFrame:CGRectMake(40,titleLbl.frame.origin.y+titleLbl.frame.size.height+2,delegate.windowWidth-50,fullnameLblSuggestedSize.height+5)];
        [address1Lbl setFrame:CGRectMake(40,fullnameLbl.frame.origin.y+fullnameLbl.frame.size.height+2,delegate.windowWidth-50,address1LblSuggestedSize.height+5)];

        [cityLbl setFrame:CGRectMake(40,address2Lbl.frame.origin.y+address2Lbl.frame.size.height+2,delegate.windowWidth-50,cityLblSuggestedSize.height+5)];
   
        [countryLbl setFrame:CGRectMake(40,cityLbl.frame.origin.y+cityLbl.frame.size.height+2,delegate.windowWidth-50,countryLblSuggestedSize.height+5)];
        [postalLbl setFrame:CGRectMake(40,countryLbl.frame.origin.y+countryLbl.frame.size.height+2,delegate.windowWidth-50,postalLblSuggestedSize.height+5)];
        [phonenoLbl setFrame:CGRectMake(40,postalLbl.frame.origin.y+postalLbl.frame.size.height+2,delegate.windowWidth-50,phonenoLblSuggestedSize.height+5)];
    }
    

    [contentView setFrame:CGRectMake(0, 0, delegate.windowWidth, phonenoLbl.frame.origin.y+phonenoLbl.frame.size.height+8)];

    [cell.contentView addSubview:contentView];
    [cell.contentView setBackgroundColor:clearcolor];
    [cell setBackgroundColor:clearcolor];
    }
    return cell;
}


#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.section==0){
        if(indexPath.row==0){
//            [self ShowMorePopup];
        }
    }else if(indexPath.section==1){
        if(indexPath.row==0){
            
        }else if(indexPath.row==1){
            
        }else if(indexPath.row==2){
//            [self changePassword];
        }
    }else if(indexPath.section==2){
        if(indexPath.row==0){
            
        }else if(indexPath.row==1){
            
        }else if(indexPath.row==2){
            //            [self getFaceBookVerfied];
            
            if([[[[delegate.userDetailTempArray objectAtIndex:0] objectForKey:@"fb_verify"] uppercaseString] isEqualToString:@"TRUE"]){
                
            }else{
//                [self getFaceBookVerfied];
            }
        }else if(indexPath.row==3){
//            [self changeLanguage];
        }
    }else if(indexPath.section==3){
//        [self SignOutDesigns];
    }
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    UIView * view = [[[UIView alloc]init]autorelease];
    [view setFrame:CGRectMake(0,0,320,0)];
    
    [view setBackgroundColor:whitecolor];
        UILabel * headerLabel = [[[UILabel alloc]init]autorelease];
        headerLabel.backgroundColor = whitecolor;
        [headerLabel setFont:[UIFont fontWithName:appFontRegular size:delegate.smallText]];
        [headerLabel setFrame:CGRectMake(10,0,delegate.windowWidth-20,30)];
        [headerLabel setTextColor:filterHeadercolor];
        if(section==0){
            [view setFrame:CGRectMake(0,0,delegate.windowWidth,30)];
            [headerLabel setText:[[delegate.languageDict objectForKey:@"default"] uppercaseString]];
            [view addSubview:headerLabel];
        }
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [headerLabel setTextAlignment:NSTextAlignmentRight];
    }

    return view;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    if(section==0){
        if([showdefaultAddressArray count]!=0)
            
            return 0;
        else
            return 0;
    }else{
        return 0;
    }
}

#pragma mark - popup
-(void) MoreBtnPopup:(id)sender
{
    if (!morePopupEnabled) {
        morePopupEnabled = true;

    int section = (int)[sender tag]/100;
    int index =((int)[sender tag] - (section*100))-1;
    
    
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
    
    UIButton * editBtn = [[[UIButton alloc] init] autorelease];
    [editBtn setFrame:CGRectMake(10, delegate.windowHeight-280, delegate.windowWidth-20, 60)];
    [editBtn setTitleColor:headercolor forState:UIControlStateNormal];
    [editBtn setBackgroundColor:opwhitecolor];
    [editBtn setTitle:[delegate.languageDict objectForKey:@"Edit"] forState:UIControlStateNormal];
    [editBtn setTag:(int)[sender tag]];
    [editBtn addTarget:self action:@selector(editAddress:) forControlEvents:UIControlEventTouchUpInside];
    [editBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [editBtn.layer setCornerRadius:2];
    [editBtn.layer setMasksToBounds:YES];
    [MoreViewPopup addSubview:editBtn];

    UIButton * DeleteBtn = [[[UIButton alloc] init] autorelease];
    [DeleteBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
    [DeleteBtn setTag:(int)[sender tag]];
    [DeleteBtn addTarget:self action:@selector(deleteAddress:) forControlEvents:UIControlEventTouchUpInside];
    [DeleteBtn setTitleColor:headercolor forState:UIControlStateNormal];
    [DeleteBtn setBackgroundColor:opwhitecolor];
    [DeleteBtn setTitle:[delegate.languageDict objectForKey:@"remove"] forState:UIControlStateNormal];
    [DeleteBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [DeleteBtn.layer setCornerRadius:2];
    [DeleteBtn.layer setMasksToBounds:YES];
    [MoreViewPopup addSubview:DeleteBtn];

    UIButton * defaultBtn = [[[UIButton alloc] init] autorelease];
    [defaultBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
    [defaultBtn setTag:(int)[sender tag]];
    [defaultBtn addTarget:self action:@selector(defaultAddress:) forControlEvents:UIControlEventTouchUpInside];
    [defaultBtn setTitleColor:headercolor forState:UIControlStateNormal];
    [defaultBtn setBackgroundColor:opwhitecolor];
    [defaultBtn setTitle:[delegate.languageDict objectForKey:@"markdefault"] forState:UIControlStateNormal];
    [defaultBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [defaultBtn.layer setCornerRadius:2];
    [defaultBtn.layer setMasksToBounds:YES];
    [MoreViewPopup addSubview:defaultBtn];
    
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

    if(section==0){
        [editBtn setFrame:CGRectMake(10, delegate.windowHeight-215, delegate.windowWidth-20, 60)];
        [DeleteBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 60)];
        [defaultBtn setFrame:CGRectMake(10, delegate.windowHeight-150, delegate.windowWidth-20, 0)];

        NSLog(@"showdefaultAddressArray:%@",showdefaultAddressArray);
    }else{
        NSLog(@"showAddressArray:%@",[showAddressArray objectAtIndex:index]);
    }
    }

}

-(void) MoreBtnPopupNew:(id)sender
{
    if (!morePopupEnabled) {
        morePopupEnabled = true;

        int section = (int)[sender tag]/100;
        
        UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
        
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
            // Cancel button tappped.
            morePopupEnabled = false;
            [self dismissViewControllerAnimated:YES completion:^{
            }];
        }]];
        [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"Edit"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            [self performSelectorOnMainThread:@selector(editAddress:) withObject:sender waitUntilDone:YES];
            [self.view endEditing:YES];
        }]];
        
        
        if(section==0){
        }else{
            
            [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"remove"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                [self performSelectorOnMainThread:@selector(deleteAddress:) withObject:sender waitUntilDone:YES];
                [self.view endEditing:YES];
            }]];
            
            [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"markdefault"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
                [self performSelectorOnMainThread:@selector(defaultAddress:) withObject:sender waitUntilDone:YES];
                [self.view endEditing:YES];
            }]];
        }
        [self presentViewController:actionSheet animated:YES completion:nil];

    }
    
}
-(void)closePopup
{
    morePopupEnabled = false;

    [self.popup hideAnimated:TRUE];
}

-(void) ShowMorePopup{

    [self.popup show];
}

#pragma mark - moreFunction

-(void)editAddress:(id)sender{
    [self closePopup];
    addEditFlag=YES;
    int section = (int)[sender tag]/100;
    int index =((int)[sender tag] - (section*100))-1;
    NSString * shippingID;

    if(section==0){
        if ([[[showdefaultAddressArray objectAtIndex:index] objectForKey:@"type"]  isEqual: @"pickup"]){
            AddPickupAddress * addeditAddressObj = [[AddPickupAddress alloc]initWithNibName:@"AddPickupAddress" bundle:nil];
            addeditAddressObj.isFirst = _isFirst;
            addeditAddressObj.titlelbl = @"edit";
            shippingID = [[showdefaultAddressArray objectAtIndex:index] objectForKey:@"pickup_shippingid"];
            [addeditAddressObj loadaddressValues:[showdefaultAddressArray objectAtIndex:index] type:@"edit"  buynow:@"NO"];
            [self.navigationController pushViewController:addeditAddressObj animated:YES];
            [addeditAddressObj release];
            
        } else {
            AddEditAddress * addeditAddressObj = [[AddEditAddress alloc]initWithNibName:@"AddEditAddress" bundle:nil];
            
            shippingID = [[showdefaultAddressArray objectAtIndex:index] objectForKey:@"shippingid"];
            addeditAddressObj.titlelbl = @"edit";
            [addeditAddressObj loadaddressValues:[showdefaultAddressArray objectAtIndex:index] type:@"edit"  buynow:@"NO"];
            [self.navigationController pushViewController:addeditAddressObj animated:YES];
            [addeditAddressObj release];
            
            
        }
    }else {
        if ([[[showAddressArray objectAtIndex:index] objectForKey:@"type"]  isEqual: @"pickup"]){
            AddPickupAddress * addeditAddressObj = [[AddPickupAddress alloc]initWithNibName:@"AddPickupAddress" bundle:nil];
            addeditAddressObj.isFirst = _isFirst;
            addeditAddressObj.titlelbl = @"edit";
            shippingID = [[showAddressArray objectAtIndex:index] objectForKey:@"pickup_shippingid"];
            [addeditAddressObj loadaddressValues:[showAddressArray objectAtIndex:index] type:@"edit"  buynow:@"NO"];
            [self.navigationController pushViewController:addeditAddressObj animated:YES];
            [addeditAddressObj release];
            
        } else {
            AddEditAddress * addeditAddressObj = [[AddEditAddress alloc]initWithNibName:@"AddEditAddress" bundle:nil];
            addeditAddressObj.isFirst = _isFirst;
            addeditAddressObj.titlelbl = @"edit";
            shippingID = [[showAddressArray objectAtIndex:index] objectForKey:@"shippingid"];
            [addeditAddressObj loadaddressValues:[showAddressArray objectAtIndex:index] type:@"edit"  buynow:@"NO"];
            [self.navigationController pushViewController:addeditAddressObj animated:YES];
            [addeditAddressObj release];
            
            
        }
    }
    
    
   // AddressScrollPage * addeditAddressObj = [[AddressScrollPage alloc]init];
//    [self.navigationController pushViewController:addeditAddressObj animated:YES];
//    [addeditAddressObj release];
    
    
     
   // [self.navigationController pushViewController:addeditAddressObj animated:YES];
    //[addeditAddressObj release];
    //    [self addShipping:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] full_name:@"demo" nick_name:@"USER" country_id:@"100" country_name:@"India" state:@"Tamilnadu" address1:@"ad one edit" address2:@"ad two" city:@"city" zip_code:@"2934023" phone_no:@"9238492834" defaultaddress:@"0" shipping_id:shippingID];
 //   }
}
-(void)deleteAddress:(id)sender{
    [self closePopup];
    int section = (int)[sender tag]/100;
    int index =((int)[sender tag] - (section*100))-1;
    if(section==0){
        if ([[[showdefaultAddressArray objectAtIndex:index] objectForKey:@"type"] isEqual: @"pickup"]){
            deleteshippingID = [[showdefaultAddressArray objectAtIndex:index] objectForKey:@"pickup_shippingid"];
        }else{
            deleteshippingID = [[showdefaultAddressArray objectAtIndex:index] objectForKey:@"shippingid"];
        }
        
    }else{
        if ([[[showAddressArray objectAtIndex:index] objectForKey:@"type"] isEqual: @"pickup"]){
            deleteshippingID = [[showAddressArray objectAtIndex:index] objectForKey:@"pickup_shippingid"];
        }else{
            deleteshippingID = [[showAddressArray objectAtIndex:index] objectForKey:@"shippingid"];
        }
      
    }
    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:nil
                                 message:[delegate.languageDict objectForKey:@"Are you sure, you want to delete address?"]
                                 preferredStyle:UIAlertControllerStyleAlert];
    
    
    
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
                                    [self removeshipping:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] shipping_id:deleteshippingID];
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
-(void)defaultAddress:(id)sender
{
    int section = (int)[sender tag]/100;
    int index =((int)[sender tag] - (section*100))-1;
    NSString * shippingID;
    NSLog(@"defaultAddress section:%d",section);
    NSLog(@"defaultAddress index:%d",index);
    if(section==0){
        if ([[[showdefaultAddressArray objectAtIndex:index] objectForKey:@"type"]  isEqual: @"pickup"]){
            
            shippingID = [[showdefaultAddressArray objectAtIndex:index] objectForKey:@"pickup_shippingid"];
            
        } else {
           
            shippingID = [[showdefaultAddressArray objectAtIndex:index] objectForKey:@"shippingid"];
        
        }
    }else {
        if ([[[showAddressArray objectAtIndex:index] objectForKey:@"type"]  isEqual: @"pickup"]){
           
            shippingID = [[showAddressArray objectAtIndex:index] objectForKey:@"pickup_shippingid"];
           
        } else {
            shippingID = [[showAddressArray objectAtIndex:index] objectForKey:@"shippingid"];

        }
    }
//    if(section==0){
//        NSLog(@"showdefaultAddressArray:%@",[[showdefaultAddressArray objectAtIndex:index] objectForKey:@"shippingid"]);
//        shippingID = [[showdefaultAddressArray objectAtIndex:index] objectForKey:@"shippingid"];
//    }else{
//        NSLog(@"showdefaultAddressArray:%@",[[showAddressArray objectAtIndex:index] objectForKey:@"shippingid"]);
//        shippingID = [[showAddressArray objectAtIndex:index] objectForKey:@"shippingid"];
//    }
    [self closePopup];
    [self startLoading];
    [self setdefaultshipping:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] shipping_id:shippingID];
}

#pragma mark - sendRequest

#pragma mark getdatas

-(void) apigetShippingAddress:(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id item_id:(NSString *)item_id
{
    NSLog(@"api_username :%@ api_password :%@  user_id :%@  item_id :%@  ",api_username ,api_password ,user_id ,item_id );
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@getShippingAddress",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&item_id=%@",restAuth,user_id,item_id];
        
    NSLog(@"USERPARAM:%@",userUpdate);
    NSLog(@"URL:%@",url);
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
                    NSMutableDictionary * dict = [[NSMutableDictionary alloc]init];
                    [dict addEntriesFromDictionary:responseDictionary];
                    [showdefaultAddressArray removeAllObjects];
                    [showAddressArray removeAllObjects];
                    if ([[[dict objectForKey:@"status"]uppercaseString]isEqualToString:@"TRUE"])
                    {
                        dict = [delegate.defensiveClassObj addressParsing:dict];
                    }
                    if([[[dict objectForKey:@"status"] uppercaseString] isEqualToString:@"TRUE"]){
                        for(int i=0;i<[[dict objectForKey:@"result"] count];i++){
                            if([[[[dict objectForKey:@"result"] objectAtIndex:i] objectForKey:@"defaultshipping"] intValue]==1){
                                
                                [showdefaultAddressArray addObject:[[dict objectForKey:@"result"] objectAtIndex:i]];
                            }else{
                                [showAddressArray addObject:[[dict objectForKey:@"result"] objectAtIndex:i]];
                            }
                        }
                        [self closePopup];
//                        [addressTableView reloadData];
                        
                    }
                    dispatch_async(dispatch_get_main_queue(), ^{
                    [self closePopup];
                    [addressTableView reloadData];
                    [self stopLoading];
                    [self checkIfhavsData];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [showdefaultAddressArray removeAllObjects];
                        [showAddressArray removeAllObjects];
                    [self closePopup];
                    [addressTableView reloadData];
                    [self stopLoading];
                    [self checkIfhavsData];
                    });
                }
            }
        }];
        [dataTask resume];
    
}
-(void)setdefaultshipping:(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id shipping_id:(NSString *)shipping_id
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@setdefaultshipping",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&shipping_id=%@",restAuth,user_id,shipping_id];
        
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
                    [self apigetShippingAddress:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@""];
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
}

-(void)removeshipping:(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id shipping_id:(NSString *)shipping_id
{
    [self startLoading];
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@removeshipping",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&shipping_id=%@",restAuth,user_id,shipping_id];
        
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
                            [self apigetShippingAddress:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@""];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
}

-(void)addShipping:(NSString *)api_username api_password:(NSString *)api_password user_id:(NSString *)user_id full_name:(NSString *)full_name nick_name:(NSString *)nick_name country_id:(NSString *)country_id country_name:(NSString *)country_name state:(NSString *)state address1:(NSString *)address1 address2:(NSString *)address2 city:(NSString *)city zip_code:(NSString *)zip_code phone_no:(NSString *)phone_no defaultaddress:(NSString *)defaultaddress shipping_id:(NSString *)shipping_id {
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@addshipping",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&full_name=%@&nick_name=%@&country_id=%@&country_name=%@&state=%@&address1=%@&address2=%@&city=%@&zip_code=%@&phone_no=%@&default=%@&shipping_id=%@",restAuth,user_id,full_name,nick_name,country_id,country_name,state,address1,address2,city,zip_code,phone_no,defaultaddress,shipping_id];
        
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
                        
                            [self apigetShippingAddress:apiusername api_password:apipassword user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@""];
                        
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
}



- (IBAction)newaddressBtnTapped:(id)sender {
    addEditFlag=YES;
    
    AddressScrollPage * addeditAddressObj = [[AddressScrollPage alloc]init];
    if (showdefaultAddressArray.count == 0){
        addeditAddressObj.checkaddres = @"newshow";
        
    }else{
        addeditAddressObj.checkaddres = @"";
    }
    [self.navigationController pushViewController:addeditAddressObj animated:YES];
    [addeditAddressObj release];
    
    
//    AddressScrollPage * addeditAddressObj = [[AddressScrollPage alloc]init];
//  //  NSMutableArray * newaddress = [[NSMutableArray alloc] init];
//   // [addeditAddressObj loadaddressValues:newaddress type:@"new" buynow:@"NO"];
//   // addeditAddressObj.isFirst = _isFirst;
//    [self.navigationController pushViewController:addeditAddressObj animated:YES];
//    [addeditAddressObj release];
}


#pragma mark - Memory Warning and dealloc

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)dealloc {
    [mainView release];
    [addressTableView release];
    [super dealloc];
}
@end
