//
//  CreateExchangePage.m
//  HSJoysale
//
//  Created by BTMANI on 24/08/15.
//  Copyright (c) 2015 BTMANI. All rights reserved.
//

#import "CreateExchangePage.h"
#import "ExchangePage.h"


@interface CreateExchangePage ()
@end

@implementation CreateExchangePage

#pragma mark - ViewLoad

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //Initialization
    
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    exchangePageArray  = [[NSMutableArray alloc]initWithCapacity:0];
    loadingErrorViewBG = [[UIView alloc]init];

    //appearence
    [self.view setBackgroundColor:BackGroundColor];
    
    //Properties
    ExchangeTableview = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-125) style:UITableViewStylePlain];
    ExchangeTableview.dataSource = self;
    ExchangeTableview.separatorColor = [UIColor clearColor];
    ExchangeTableview.delegate = self;
    ExchangeTableview.backgroundColor = [UIColor clearColor];
    [self.view addSubview:ExchangeTableview];

    UIView *saveview = [[UIView alloc]init];
    if (is_iPhoneX) {
        [saveview setFrame:CGRectMake(0, delegate.windowHeight-160, delegate.windowWidth, 80)];
    }else{
        [saveview setFrame:CGRectMake(0, delegate.windowHeight-125, delegate.windowWidth, 65)];
    }
    [saveview setBackgroundColor:whitecolor];
    [self.view addSubview:saveview];
    
    
    UIButton *CancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [CancelBtn setBackgroundColor:AppThemeColor];
    [CancelBtn setTag:1000];
    [CancelBtn setFrame:CGRectMake(10,10,(delegate.windowWidth/2)-10,40)];
    [CancelBtn.layer setCornerRadius:3];
    CancelBtn.layer.masksToBounds=YES;
    [CancelBtn setTitle:[delegate.languageDict objectForKey:@"cancel"] forState:UIControlStateNormal];
    [CancelBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [CancelBtn addTarget:self action:@selector(closeBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [CancelBtn setTitleColor:whitecolor forState:UIControlStateNormal];
    CancelBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:16];
    [saveview addSubview:CancelBtn];

    
    UIButton *OkBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [OkBtn setBackgroundColor:clearcolor];
    [OkBtn.layer setBorderWidth:1];
    [OkBtn.layer setCornerRadius:3];
    OkBtn.layer.masksToBounds=YES;

    [OkBtn.layer setBorderColor:AppThemeColor.CGColor
     ];    [OkBtn setTag:1000];
    [OkBtn setFrame:CGRectMake(CancelBtn.frame.size.width+CancelBtn.frame.origin.x+10,10,(delegate.windowWidth/2)-30,40)];
    [OkBtn setTitle:[delegate.languageDict valueForKey:@"create"] forState:UIControlStateNormal];
    [OkBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [OkBtn addTarget:self action:@selector(createExchangeBtn) forControlEvents:UIControlEventTouchUpInside];
    OkBtn.titleLabel.font = [UIFont fontWithName:appFontRegular size:16];
    [OkBtn setTitleColor:AppThemeColor forState:UIControlStateNormal];
    [saveview addSubview:OkBtn];
    
    
    //Function Call
    [self noItemFindFunction];
    [self loadingIndicator];
    [self loadExchangePageDetails];
    [self barButtonFunction];
    
    //Functionalities
    ExchangeBtnFlag=NO;
    imageSelectedIndex = -1;
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark - If no data in parsing it show alert

-(void) noItemFindFunction
{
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
    [noItemFindLabel setText:[delegate.languageDict objectForKey:@"noItemfound"]];
    [noItemFindLabel setTextColor:NoItemFindColor];
    [noItemFindLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [loadingErrorViewBG addSubview:noItemFindLabel];
    noItemFindLabel.frame = CGRectMake(delegate.windowWidth/2-125,sorryTextLabel.frame.size.height+sorryTextLabel.frame.origin.y,250,30);
    [noItemFindLabel setTextAlignment:NSTextAlignmentCenter];
    [ExchangeTableview addSubview:loadingErrorViewBG];
}


#pragma mark  show and hide noitemfound

-(void)checkIfhavsData
{
    if ([exchangePageArray count] == 0)
    {
        [loadingErrorViewBG setHidden:NO];
    }
    else
    {
        [loadingErrorViewBG setHidden:YES];
    }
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
}

-(void) startLoadig
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
}

-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
}

#pragma mark - Navigation Item

-(void) barButtonFunction
{
    [self.navigationController setNavigationBarHidden:NO];
    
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
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"exchangetobuy"]];
    [titleLabel setTextColor:[UIColor whiteColor]];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(55+[HSUtility adjustablePadding],7,delegate.windowWidth-120,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentLeft];
    
    
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark  Back Button Action

-(void)backBtnClicked
{
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - Load user Items

-(void) loadExchangePageDetails
{
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    if (imageSelectedIndex>=0)
    {
        [self apiCallingFunction:apiusername api_password:apipassword type:@"moreitems" price:@"" search_key:@"" category_id:@"" subcategory_id:@"" user_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] item_id:@"itemid" seller_id:[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"] sorting_id:@"1" offset:@"0" limit:@"100" lat:@"9.925201" lon:@"78.119775" posted_within:@"100" distance:@"" distance_type:delegate.distancestring lang_type:[delegate languageSelected]];
    }
}

#pragma mark CallingApiModal
-(void) apiCallingFunction:(NSString*)api_username api_password:(NSString*)api_password type:(NSString *)type price:(NSString *)price search_key:(NSString *)search_key category_id:(NSString *)category_id subcategory_id:(NSString *)subcategory_id user_id:(NSString *)user_id item_id:(NSString *)item_id seller_id:(NSString *)seller_id sorting_id:(NSString *)sorting_id offset:(NSString *)offset limit:(NSString *)limit lat:(NSString *)lat lon:(NSString *)lon posted_within:(NSString *)posted_within distance:(NSString*)distance distance_type:(NSString *)distance_type lang_type:(NSString*)lang_type
{
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@getItems",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&type=%@&price=%@&search_key=%@&category_id=%@&subcategory_id=%@&user_id=%@&item_id=%@&seller_id=%@&sorting_id=%@&offset=%@&limit=%@&lat=%@&lon=%@&posted_within=%@&distance=%@&distance_type=%@&lang_type=%@",restAuth,type,price,search_key,category_id,subcategory_id,user_id,item_id,seller_id,sorting_id,offset,limit,lat,lon,posted_within,distance,distance_type,lang_type];
        
        //create the Method "GET" or "POST"
    NSLog(@"getItems_url: %@",url);
    NSLog(@"getItems_params: %@",userUpdate);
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
                NSLog(@"getItems_response: %@",responseDictionary);
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [exchangePageArray addObjectsFromArray:[[responseDictionary objectForKey:@"result"]objectForKey:@"items"]];
                        [ExchangeTableview reloadData];
                        [self performSelectorOnMainThread:@selector(checkIfhavsData) withObject:nil waitUntilDone:NO];
                        [self stopLoading];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                    [self performSelectorOnMainThread:@selector(checkIfhavsData) withObject:nil waitUntilDone:NO];
                    [self stopLoading];
                    });

                }
            }
        }];
        [dataTask resume];
}


#pragma mark - UITable datasource and delegate
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return ([exchangePageArray count]/2)+([exchangePageArray count]%2);
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *identifier = @"Cell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    
    if (cell == nil)
    {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
    }
    
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    
    @try {
        int indexrow = (int) indexPath.row * 2;
        
        UIView * contentview = [[[UIView alloc]init]autorelease];
        [contentview setBackgroundColor:[UIColor clearColor]];
        [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,150)];
        contentview.layer.masksToBounds=YES;
        
        UIImageView * exchangeImageview = [[[UIImageView alloc]init]autorelease];
        [exchangeImageview setBackgroundColor:[UIColor clearColor]];
        exchangeImageview.layer.borderWidth = 0;
        exchangeImageview.layer.borderColor = AdvanceSearchPageColor.CGColor;
        [exchangeImageview setUserInteractionEnabled:YES];
        [exchangeImageview setContentMode:UIViewContentModeScaleAspectFill];
        exchangeImageview.layer.masksToBounds=YES;
        if([[[exchangePageArray objectAtIndex:indexrow]objectForKey:@"photos"] count]>0){
            if (![[[exchangePageArray objectAtIndex:indexrow]objectForKey:@"stream_thumbnail"] isEqual: @""]){
                [exchangeImageview sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[exchangePageArray objectAtIndex:indexrow]objectForKey:@"stream_thumbnail"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
            }else{
                [exchangeImageview sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[exchangePageArray objectAtIndex:indexrow]objectForKey:@"photos"]objectAtIndex:0] objectForKey:@"item_url_main_350"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
            }
        }else{
            if (![[[exchangePageArray objectAtIndex:indexrow]objectForKey:@"stream_thumbnail"] isEqual: @""]){
                [exchangeImageview sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[exchangePageArray objectAtIndex:indexrow]objectForKey:@"stream_thumbnail"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
            }else{
                [exchangeImageview setImage:[UIImage imageNamed:@"defaultuser"]];
            }
        }
        [exchangeImageview setFrame:CGRectMake(0,0,((contentview.frame.size.width/2)),150)];
        [contentview addSubview:exchangeImageview];
        
        UIButton * ExchangeBtnOne = [UIButton buttonWithType:UIButtonTypeCustom];
        [ExchangeBtnOne setFrame:CGRectMake(0,0,contentview.frame.size.width/2,150)];
        [contentview addSubview:ExchangeBtnOne];
        NSLog(@"Stream Thumbnail: %@", [[exchangePageArray objectAtIndex:indexrow] objectForKey:@"post_type"]);

//        if ([[[exchangePageArray objectAtIndex:indexrow]objectForKey:@"stream_status"] isEqual: @"1"]){
        if ([[[exchangePageArray objectAtIndex:indexrow]objectForKey:@"post_type"] isEqual: @"photo"]){
            [ExchangeBtnOne addTarget:self action:@selector(selectedExchange:) forControlEvents:UIControlEventTouchUpInside];
            [ExchangeBtnOne setTag:indexrow];
        }else{
            [ExchangeBtnOne addTarget:self action:@selector(selectedExchange1:) forControlEvents:UIControlEventTouchUpInside];
            [ExchangeBtnOne setTag:indexrow];
        }
        
        if([exchangePageArray count]!=1)
        {
            UIImageView * exchangeImageviewOne = [[[UIImageView alloc]init]autorelease];
            [exchangeImageviewOne setBackgroundColor:[UIColor clearColor]];
            exchangeImageviewOne.layer.borderWidth = 0;
            exchangeImageviewOne.layer.borderColor = AdvanceSearchPageColor.CGColor;
            [exchangeImageviewOne setUserInteractionEnabled:YES];
            [exchangeImageviewOne setContentMode:UIViewContentModeScaleAspectFill];
            exchangeImageviewOne.layer.masksToBounds=YES;
            [exchangeImageviewOne setFrame:CGRectMake(((contentview.frame.size.width/2)),0,((contentview.frame.size.width/2)),150)];
            
            UIButton * ExchangeBtntwo = [[UIButton alloc] init];
            [ExchangeBtntwo setFrame:CGRectMake((contentview.frame.size.width/2),0,contentview.frame.size.width/2,150)];
            if(([exchangePageArray count]/2)+([exchangePageArray count]%2)-1==indexPath.row)
            {
                if ([exchangePageArray count]>indexrow+1)
                {
                    if([[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"photos"]>0){
                        if (![[[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"stream_thumbnail"] isEqual: @""]){
                            [exchangeImageviewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"stream_thumbnail"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
                            [ExchangeBtntwo setTag:indexrow+1];
                        }else{
                            [exchangeImageviewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"photos"]objectAtIndex:0] objectForKey:@"item_url_main_350"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
                            [ExchangeBtntwo setTag:indexrow+1];
                        }

                        
                    }else{
                        if (![[[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"stream_thumbnail"] isEqual: @""]){
                            [exchangeImageviewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"stream_thumbnail"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
                            [ExchangeBtntwo setTag:indexrow+1];
                        }else{
                            [exchangeImageviewOne setImage:[UIImage imageNamed:@"defaultuser"]];
                        }
                    }
                }
                else
                {
                    
                }
//                if ([[[exchangePageArray objectAtIndex:indexrow]objectForKey:@"stream_status"] isEqual: @"1"]){
                if ([[[exchangePageArray objectAtIndex:indexrow]objectForKey:@"post_type"] isEqual: @"photo"]){
                    [ExchangeBtntwo addTarget:self action:@selector(selectedExchange:) forControlEvents:UIControlEventTouchUpInside];
                }else{
                    [ExchangeBtnOne addTarget:self action:@selector(selectedExchange1:) forControlEvents:UIControlEventTouchUpInside];
//                    [ExchangeBtnOne setTag:indexrow];
                }
                [contentview addSubview:exchangeImageviewOne];
                [contentview addSubview:ExchangeBtntwo];
            }
            else
            {
                if([[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"photos"]>0){
//                    [exchangeImageviewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"photos"]objectAtIndex:0] objectForKey:@"item_url_main_350"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
                    if (![[[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"stream_thumbnail"] isEqual: @""]){
                        [exchangeImageviewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"stream_thumbnail"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
                        [ExchangeBtntwo setTag:indexrow+1];
                    }else{
                        [exchangeImageviewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"photos"]objectAtIndex:0] objectForKey:@"item_url_main_350"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
                        [ExchangeBtntwo setTag:indexrow+1];
                    }
                }else{
                    if (![[[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"stream_thumbnail"] isEqual: @""]){
                        [exchangeImageviewOne sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[exchangePageArray objectAtIndex:indexrow+1]objectForKey:@"stream_thumbnail"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
                        [ExchangeBtntwo setTag:indexrow+1];
                    }else{
                        [exchangeImageviewOne setImage:[UIImage imageNamed:@"defaultuser"]];
                    }
                }
                [ExchangeBtntwo setTag:indexrow+1];
//                if ([[[exchangePageArray objectAtIndex:indexrow]objectForKey:@"stream_status"] isEqual: @"1"]){
                if ([[[exchangePageArray objectAtIndex:indexrow]objectForKey:@"post_type"] isEqual: @"photo"]){
                    [ExchangeBtntwo addTarget:self action:@selector(selectedExchange:) forControlEvents:UIControlEventTouchUpInside];
                }else{
                    [ExchangeBtnOne addTarget:self action:@selector(selectedExchange1:) forControlEvents:UIControlEventTouchUpInside];
//                    [ExchangeBtnOne setTag:indexrow];
                }
                
                [contentview addSubview:exchangeImageviewOne];
                [contentview addSubview:ExchangeBtntwo];
                
            }
        }
        
        UIImageView *selectedimg = [[[UIImageView alloc] init]autorelease];
        [selectedimg setBackgroundColor:[UIColor colorWithRed:0.0/255.0 green:0.0/255.0 blue:0.0/255.0 alpha:0.56]];
        [selectedimg setImage:[UIImage imageNamed:@"CheckBoxWhite.png"]];
        [selectedimg setContentMode:UIViewContentModeCenter];
        if(imageSelectedIndex==indexrow){
            [selectedimg setFrame:CGRectMake(0,0,contentview.frame.size.width/2,150)];
            [contentview addSubview:selectedimg];
        }
        if(imageSelectedIndex==indexrow+1){
            [selectedimg setFrame:CGRectMake(contentview.frame.size.width/2,0,contentview.frame.size.width/2,150)];
            [contentview addSubview:selectedimg];
        }
        [cell.contentView addSubview:contentview];
        [cell.contentView setBackgroundColor:[UIColor clearColor]];
        [cell setBackgroundColor:[UIColor clearColor]];
        
    } @catch (NSException *exception) {
        NSLog(@"Exception : %@",exception);
    } @finally {
        
    }
    return cell;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 150;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}


#pragma  mark - other user Selected Items
-(void) getExchangePageDate:(NSMutableArray*)localexchangeArray
{
    exchangeDataArray  = [[NSMutableArray alloc]initWithCapacity:0];
    [exchangeDataArray addObject:localexchangeArray];
    NSLog(@"ID Value: %@", [[exchangeDataArray objectAtIndex:0] objectForKey:@"id"]);

}




#pragma mark - BtnAction
-(void)closeBtnClicked
{
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark  Select Exchange Product

-(void) selectedExchange:(id) sender
{
    imageSelectedIndex=(int)[sender tag];
    [ExchangeTableview reloadData];
}
-(void) selectedExchange1:(id) sender
{
    [self showAlertconroll:@"This product is processing so kindly choose any other product" tag:0];
}

#pragma mark create Exchange
-(void)createExchangeBtn
{
    if(!ExchangeBtnFlag){
        ExchangeBtnFlag=YES;
        if(imageSelectedIndex>=0)
        {
                NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
                NSString *urlString = [NSString stringWithFormat:@"%@createexchange",restSiteURL];
                NSURL *url = [NSURL URLWithString:urlString];
                NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&myitem_id=%@&exchangeitem_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[exchangeDataArray objectAtIndex:0]objectForKey:@"id"],[[exchangePageArray objectAtIndex:imageSelectedIndex]objectForKey:@"id"]];
                
                //create the Method "GET" or "POST"
                [urlRequest setHTTPMethod:@"POST"];
                [urlRequest setURL:url];
            NSLog(@"exchange_baseUrl: %@",url);
            NSLog(@"exchange_params: %@",userUpdate);
                //Convert the String to Data
                NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
                
                //Apply the data to the body
                [urlRequest setHTTPBody:data1];
                
                NSURLSession *session = [NSURLSession sharedSession];
                NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                    if(data!=nil) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            NSError *parseError = nil;
                            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                            NSLog(@"exchange_response: %@",responseDictionary);
                            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                            {
                                [self showAlertconroll:[delegate.languageDict objectForKey:@"exchange_created_successfully"] tag:1];
                            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                                [HSUtility adminDisable];
                            }
                            else
                            {
                                
                                ExchangeBtnFlag = NO;
                                NSString * message = @"";
                                if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Product has been soldout unexpectedly"]){
                                    message = [delegate.languageDict objectForKey:@"product_has_been_soldout_unexpectedly"];
                                }else if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Your choosen Product has been soldout, choose a different one"]){
                                    message = [delegate.languageDict objectForKey:@"Product_soldout_choose_different"];
                                }else if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Exchange Request for this product has been blocked"]){
                                    message = [delegate.languageDict objectForKey:@"Exchange_Request_blocked"];
                                }else if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Exchange Request exists. Please check Your Exchanges"]){
                                    message = [delegate.languageDict objectForKey:@"Exchange_Request_exists"];
                                }else{
                                    message = [responseDictionary objectForKey:@"message"];
                                }
                                [self showAlertconroll:message tag:0];
                            }
                        });

                    }
                }];
                [dataTask resume];
        }
        else
        {
            ExchangeBtnFlag=NO;
            [self showAlertconroll:@"Please select the item to exchange" tag:0];
        }
    }
}




#pragma mark - alert

-(void) showAlertconroll:(NSString*)message tag:(int)tag
{
    UIAlertController *controller = [UIAlertController alertControllerWithTitle: @""
                                                                    message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict valueForKey:@"ok"] style: UIAlertActionStyleDestructive handler: ^(UIAlertAction *action) {
        if (tag==1)
        {
            delegate.exchangeTypeIndex = 1;
            ExchangePage * exchangePageObj = [[ExchangePage alloc]initWithNibName:@"ExchangePage" bundle:nil];
            [self.navigationController pushViewController:exchangePageObj animated:YES];
            [exchangePageObj release];
        }
    }];
    [controller addAction: alertAction];
    [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}
@end
