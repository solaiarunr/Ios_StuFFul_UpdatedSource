/*
 PTSMessagingCell.m
 
 Copyright (C) 2012 pontius software GmbH
 
 This program is free software: you can redistribute and/or modify
 it under the terms of the Createive Commons (CC BY-SA 3.0) license
*/

#import "PTSMessagingCell.h"
#import "AppDelegate.h"
#import "SDWebImage/UIImageView+WebCache.h"
@implementation PTSMessagingCell

// space between text and image horizontal
static CGFloat textMarginHorizontal = 10.0f;
// space between text and image Veritical
static CGFloat textMarginVertical = 7.5f;
// Message Text Size
static CGFloat messageTextSize = 17.0;


@synthesize sent,type, messageLabel, messageView, timeLabel, avatarImageView, balloonView,backgroundImage,showimage,showTime,priceLabel,titleLabel,firstview,secondview,messagetimeLabel,ChatImageView,imageLoader,loadBG,offerStatus,acceptBtn,declineBtn,buttonView,declineView,declineImage,decline_proImage,declineTimeLbl,declinePriceLbl,declineTitleLbl,acceptView,acceptImage,acceptTimeLbl,acceptPriceLbl,acceptTitleLbl,accept_proImage,offerBuyNowBtn,offer_type,buyNow_Status,item_status,deletProLbl,deleteProImage;

#pragma mark -
#pragma mark Static methods

+(CGFloat)textMarginHorizontal {
    return textMarginHorizontal;
}

+(CGFloat)textMarginVertical {
    return textMarginVertical;
}

+(CGFloat)maxTextWidth {
    //Maximum width of message label
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    return delegate.windowWidth-100;
}

+(CGFloat)maxTitleTextWidth {
    //Maximum width of message label
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    return delegate.windowWidth-20;
}

+(CGFloat)maxTypeMsgTextWidth {
    //Maximum width of message label
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    return delegate.windowWidth-120;
}

//message label text width and height returned
+(CGSize)messageSize:(NSString*)message {
    
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    return [delegate.sizeMakeClass lableSuggetionSize:message font:[UIFont fontWithName:appFontRegular size:messageTextSize] lableWidth:[PTSMessagingCell maxTextWidth] lableHeight:CGFLOAT_MAX];
}

+(CGSize)tilteSize:(NSString*)message {
    
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    return [delegate.sizeMakeClass lableSuggetionSize:message font:[UIFont fontWithName:appFontRegular size:messageTextSize] lableWidth:[PTSMessagingCell maxTitleTextWidth ] lableHeight:CGFLOAT_MAX];
}

+(CGSize)typeMsgSize:(NSString*)message {
    
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    return [delegate.sizeMakeClass lableSuggetionSize:message font:[UIFont fontWithName:appFontRegular size:messageTextSize] lableWidth:[PTSMessagingCell maxTypeMsgTextWidth] lableHeight:CGFLOAT_MAX];
}

+(UIImage*)balloonImage:(BOOL)sent isSelected:(BOOL)selected {
    if (sent == YES && selected == YES) {
        return [UIImage imageNamed:@"balloon_right"];

//        return [[UIImage imageNamed:@"balloon_right"] stretchableImageWithLeftCapWidth:24 topCapHeight:15];
    } else if (sent == YES && selected == NO) {
        return [UIImage imageNamed:@"balloon_right"];

//        return [[UIImage imageNamed:@"balloon_right"] stretchableImageWithLeftCapWidth:24 topCapHeight:15];
    } else if (sent == NO && selected == YES) {
        return [UIImage imageNamed:@"balloon_left"];

//        return [[UIImage imageNamed:@"balloon_left"] stretchableImageWithLeftCapWidth:24 topCapHeight:15];
    } else {
        return [UIImage imageNamed:@"balloon_left"];

//        return [[UIImage imageNamed:@"balloon_left"] stretchableImageWithLeftCapWidth:24 topCapHeight:15];
    }
}

#pragma mark -
#pragma mark Object-Lifecycle/Memory management

-(id)initMessagingCellWithReuseIdentifier:(NSString*)reuseIdentifier {
    if (self = [super initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil]) {
        /*Selection-Style of the TableViewCell will be 'None' as it implements its own selection-style.*/
        [[self.contentView subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
        
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        
        /*Now the basic view-lements are initialized...*/
        
        messageView = [[UIView alloc] initWithFrame:CGRectZero];
        messageView.autoresizingMask = UIViewAutoresizingFlexibleHeight;
        firstview = [[UIView alloc] initWithFrame:CGRectZero];
        secondview = [[UIView alloc] initWithFrame:CGRectZero];
        
        balloonView = [[UIImageView alloc] initWithFrame:CGRectZero];
        backgroundImage = [[UIImageView alloc] initWithFrame:CGRectZero];
        
        deleteProImage = [[UIImageView alloc]init];
        deletProLbl = [[UILabel alloc]init];
        
        AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
        
        buttonView = [[UIView alloc]initWithFrame:CGRectZero];
        [buttonView setBackgroundColor:BackGroundColor];

        acceptBtn  = [[UIButton alloc]initWithFrame:CGRectZero];
        acceptBtn.titleLabel.font = [UIFont systemFontOfSize:messageTextSize];
        [acceptBtn setTitle:[delegate.languageDict objectForKey:@"accept"] forState:UIControlStateNormal];
        [acceptBtn setBackgroundColor:whitecolor];
        [acceptBtn setTitleColor:Appgreencolor forState:UIControlStateNormal];
        
        
        
        
        declineBtn  = [[UIButton alloc]initWithFrame:CGRectZero];
        declineBtn.titleLabel.font = [UIFont systemFontOfSize:messageTextSize];
        [declineBtn setTitle:[delegate.languageDict objectForKey:@"decline"] forState:UIControlStateNormal];
        [declineBtn setBackgroundColor:whitecolor];
        [declineBtn setTitleColor:LightTextColor forState:UIControlStateNormal];
        [self.buttonView addSubview:acceptBtn];
        [self.buttonView addSubview:declineBtn];
        
        
        


        messageLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        titleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        priceLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        timeLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        loadBG = [[UIView alloc] initWithFrame:CGRectZero];
        [loadBG setBackgroundColor:LightBlackBGcolor];
        
        avatarImageView = [[UIImageView alloc] initWithImage:nil];
        avatarImageView.contentMode = UIViewContentModeScaleAspectFill;
        messagetimeLabel = [[UILabel alloc]initWithFrame:CGRectZero];
        imageLoader = [[BLMultiColorLoader alloc]initWithFrame:CGRectZero];
        imageLoader.lineWidth = 2.0;
        imageLoader.colorArray = [NSArray arrayWithObjects:whitecolor, nil];


        declineView = [[UIView alloc]initWithFrame:CGRectZero];
        declineImage = [[UIImageView alloc]initWithFrame:CGRectZero];
        declineTitleLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        declinePriceLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        decline_proImage = [[UIImageView alloc]initWithFrame:CGRectZero];
        decline_proImage.contentMode = UIViewContentModeScaleAspectFill;
        declineTimeLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        
        
        acceptView = [[UIView alloc]initWithFrame:CGRectZero];
        acceptImage = [[UIImageView alloc]initWithFrame:CGRectZero];
        acceptTitleLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        acceptPriceLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        accept_proImage = [[UIImageView alloc]initWithFrame:CGRectZero];
        accept_proImage.contentMode = UIViewContentModeScaleAspectFill;

        acceptTimeLbl = [[UILabel alloc]initWithFrame:CGRectZero];
        offerBuyNowBtn = [[UIButton alloc]initWithFrame:CGRectZero];

        
        offerBuyNowBtn.titleLabel.font = [UIFont systemFontOfSize:14];
        [offerBuyNowBtn setTitle:[delegate.languageDict objectForKey:@"buynow"] forState:UIControlStateNormal];
        [offerBuyNowBtn setBackgroundColor:Appgreencolor];
        [offerBuyNowBtn setTitleColor:whitecolor forState:UIControlStateNormal];
        [offerBuyNowBtn.layer setCornerRadius:3.0];
        
        
        ChatImageView = [[UIImageView alloc] initWithImage:nil];
        ChatImageView.contentMode = UIViewContentModeScaleAspectFill;

        /*Message-Label*/
        self.messageLabel.backgroundColor = clearcolor;
        self.messageLabel.font = [UIFont systemFontOfSize:messageTextSize];
        self.messageLabel.lineBreakMode = NSLineBreakByWordWrapping;
        self.messageLabel.numberOfLines = 0;
        [self.messageLabel setTextColor:filterHeadercolor];
    
        //messagetimeLabel
        self.messagetimeLabel.backgroundColor = clearcolor;
        self.messagetimeLabel.font = [UIFont systemFontOfSize:13];
        self.messagetimeLabel.lineBreakMode = NSLineBreakByWordWrapping;
        self.messagetimeLabel.numberOfLines = 0;
        [self.messagetimeLabel setTextColor:CommentDaysTextColor];

        /*titleLabel-Label*/
        self.titleLabel.backgroundColor = clearcolor;
        self.titleLabel.font = [UIFont systemFontOfSize:messageTextSize];
        self.titleLabel.lineBreakMode = NSLineBreakByWordWrapping;
        self.titleLabel.numberOfLines = 0;
        [self.titleLabel setTextColor:filterHeadercolor];
        
        self.deletProLbl.backgroundColor = clearcolor;
        self.deletProLbl.font = [UIFont systemFontOfSize:messageTextSize];
        self.deletProLbl.lineBreakMode = NSLineBreakByWordWrapping;
        self.deletProLbl.numberOfLines = 0;
        [self.deletProLbl setTextColor:whitecolor];
        
        

        
        /*PriceLable */
        
        self.priceLabel.backgroundColor = AppThemeColor;
        self.priceLabel.font = [UIFont systemFontOfSize:13];
        [self.priceLabel setTextColor:whitecolor];
        [self.priceLabel setTextAlignment:NSTextAlignmentCenter];
        self.priceLabel.layer.cornerRadius=3;
        self.priceLabel.layer.masksToBounds=YES;
        
        self.acceptTitleLbl.font = [UIFont systemFontOfSize:14];
        [self.acceptTitleLbl setTextColor:Appgreencolor];
        self.acceptPriceLbl.font = [UIFont boldSystemFontOfSize:12.0f];
        [self.acceptPriceLbl setTextColor:filterHeadercolor];
        self.acceptTimeLbl.font = [UIFont systemFontOfSize:12.0f];
        [self.acceptTimeLbl setTextColor:CommentDaysTextColor];
        
        self.declineTitleLbl.font = [UIFont systemFontOfSize:14];
        [self.declineTitleLbl setTextColor:AppThemeColor];
        self.declinePriceLbl.font = [UIFont boldSystemFontOfSize:12.0f];
        [self.declinePriceLbl setTextColor:filterHeadercolor];
        self.declineTimeLbl.font = [UIFont systemFontOfSize:12.0f];
        [self.declineTimeLbl setTextColor:CommentDaysTextColor];
        
        /*Time-Label*/
        self.timeLabel.font = [UIFont boldSystemFontOfSize:12.0f];
        self.timeLabel.textColor = CommentDaysTextColor;
        self.timeLabel.backgroundColor = [UIColor clearColor];
        
        /*...and adds them to the view.*/
        [self.messageView addSubview: self.backgroundImage];

        [self.messageView addSubview: self.balloonView];

        [self.messageView addSubview: self.messageLabel];

        
        
        [self.contentView addSubview: self.messageView];
        if(![self.type isEqualToString:@"message"]){
            [self.contentView addSubview: self.avatarImageView];
            [self.contentView addSubview: self.titleLabel];
            NSLog(@"self.type:%@",self.type);
            if(![self.type isEqualToString:@"about"]){
                [self.contentView addSubview: self.priceLabel];
            }
        }
        
//
        [self.messageView setBackgroundColor:[UIColor redColor]];
        [self.contentView addSubview: self.timeLabel];
        [self.contentView addSubview: self.messagetimeLabel];
        [self.contentView addSubview: self.buttonView];
        [self.contentView addSubview: self.acceptView];
        [self.contentView addSubview:self.declineView];
        [self.contentView setBackgroundColor:[UIColor clearColor]];

        //[self.contentView setBackgroundColor:[UIColor clearColor]];



        /*...and a gesture-recognizer, for LongPressure is added to the view.*/
        UILongPressGestureRecognizer *recognizer = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleLongPress:)];
        [recognizer setMinimumPressDuration:1.0f];
        [self addGestureRecognizer:recognizer];
    }
    
    return self;
}


#pragma mark -
#pragma mark Layouting

- (void)layoutSubviews
{
    /*This method layouts the TableViewCell. It calculates the frame for the different subviews, to set the layout according to size and orientation.*/
    
    /*Calculates the size of the message. */
    AppDelegate * delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    CGSize textSize = [PTSMessagingCell messageSize:self.messageLabel.text];
    CGSize titleSize = [PTSMessagingCell tilteSize:self.titleLabel.text];
    CGSize typMsgSize = [PTSMessagingCell typeMsgSize:self.messageLabel.text];

    
    
    firstview.frame = CGRectMake(12, 7, (delegate.windowWidth/2)-55, 1);
    firstview.backgroundColor= clearcolor;;
    
    secondview.frame = CGRectMake((delegate.windowWidth/2)+45, 7, (delegate.windowWidth/2)-55, 1);
    secondview.backgroundColor= clearcolor;;

    
    /*Calculates the size of the timestamp.*/
    //    CGSize dateSize = [self.timeLabel.text sizeWithFont:self.timeLabel.font forWidth:[PTSMessagingCell maxTextWidth] lineBreakMode:NSLineBreakByClipping];
    
    
    /*Initializes the different frames , that need to be calculated.*/
    CGRect ballonViewFrame = CGRectZero;
    CGRect titlelabelFrame = CGRectZero;
    CGRect priceLabelFrame = CGRectZero;
    CGRect messageLabelFrame = CGRectZero;
    CGRect messagetimeLabelframe = CGRectZero;
    CGRect timeLabelFrame = CGRectZero;
    CGRect avatarImageFrame = CGRectZero;
    CGRect topview = CGRectZero;
    CGRect ChatImageFrame = CGRectZero;
    CGRect loaderFrame = CGRectZero;
    CGRect buttonViewFrame = CGRectZero;
    CGRect acceptBtnFrame = CGRectZero;
    CGRect declineBtnFrame = CGRectZero;
    CGRect acceptViewFrame = CGRectZero;
    CGRect acceptImageFrame = CGRectZero;
    CGRect acceptTitleFrame = CGRectZero;
    CGRect acceptPriceFrame = CGRectZero;
    CGRect acceptProductImageFrame = CGRectZero;
    CGRect acceptTimeFrame = CGRectZero;
    CGRect buynowBtnFrame = CGRectZero;
    CGRect declineViewFrame = CGRectZero;
    CGRect declineImageFrame = CGRectZero;
    CGRect declineTitleFrame = CGRectZero;
    CGRect declinePriceFrame = CGRectZero;
    CGRect declineProductImageFrame = CGRectZero;
    CGRect declineTimeFrame = CGRectZero;
    CGRect deleteLblFrame = CGRectZero;
    CGRect deleteImageFrame = CGRectZero;
    
    [self.messagetimeLabel setHidden:NO];

    
    [self.messagetimeLabel setTextColor:CommentDaysTextColor];
    self.messagetimeLabel.backgroundColor = [UIColor clearColor];

    float dateHeight = 15;
    
    if([self.type isEqual:@"message"])
    {
        float minimumMessageWidth = 100;
        if (self.sent == YES) {
            
            avatarImageFrame = CGRectMake(0.0f, timeLabelFrame.size.height,0.0f,0.0f);
            if (self.showTime)
            {
                ballonViewFrame = CGRectMake((self.frame.size.width - (textSize.width + 2*textMarginHorizontal))-20,25, textSize.width + 2*textMarginHorizontal, textSize.height + 2*textMarginVertical);
                timeLabelFrame = CGRectMake(0,5,delegate.windowWidth, dateHeight);
                topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,25, 10, 14);
                [self.timeLabel setHidden:NO];
            }
            else
            {
                ballonViewFrame = CGRectMake((self.frame.size.width - (textSize.width + 2*textMarginHorizontal))-20,5, textSize.width + 2*textMarginHorizontal, textSize.height + 2*textMarginVertical);
                topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,5, 10, 14);
                [self.timeLabel setHidden:YES];
            }
            messageLabelFrame = CGRectMake((self.frame.size.width - (textSize.width + textMarginHorizontal))-20,  ballonViewFrame.origin.y + textMarginVertical, textSize.width, textSize.height);
            
            if (ballonViewFrame.size.width<minimumMessageWidth)
            {
                ballonViewFrame.origin.x =self.frame.size.width -minimumMessageWidth-20;
                ballonViewFrame.size.width =minimumMessageWidth;
            }
            ballonViewFrame.size.height = ballonViewFrame.size.height+20;
            messagetimeLabelframe = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-65,  ballonViewFrame.origin.y + ballonViewFrame.size.height-25, 65, 20);

            [self.messagetimeLabel setTextAlignment:NSTextAlignmentLeft];

            [self.timeLabel setTextAlignment:NSTextAlignmentCenter];
            self.backgroundImage.image = [[UIImage imageNamed:@"balloontopblue.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
           // [backgroundImage setImage:[[UIImage imageNamed:@"balloontopblue.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
            [self.backgroundImage setTintColor:declineColor];
            [self.balloonView setBackgroundColor:declineColor];//chatBGBlue
            [self.messageLabel setTextColor:filterHeadercolor];
            
            
        }
        else
        {
            avatarImageFrame = CGRectMake(5.0f, timeLabelFrame.size.height,0.0f, 0.0f);
            if (self.showTime)
            {
                ballonViewFrame = CGRectMake(20,25, textSize.width + 2*textMarginHorizontal, textSize.height + 2*textMarginVertical);
                timeLabelFrame = CGRectMake(0,5,delegate.windowWidth, dateHeight);
                topview = CGRectMake(12,25, 10, 14);
                [self.timeLabel setHidden:NO];
            }
            else
            {
                ballonViewFrame = CGRectMake(20,5, textSize.width + 2*textMarginHorizontal, textSize.height + 2*textMarginVertical);
                timeLabelFrame = CGRectMake(0,ballonViewFrame.origin.y+ballonViewFrame.size.height+4,delegate.windowWidth, dateHeight);
                topview = CGRectMake(12,5, 10, 14);
                [self.timeLabel setHidden:YES];
            }
            
            messageLabelFrame = CGRectMake(textMarginHorizontal+20.0f, ballonViewFrame.origin.y + textMarginVertical, textSize.width, textSize.height);
            //        timeLabelFrame = CGRectMake(25, (textSize.height + 2*textMarginVertical),self.cellwindowWidth, dateHeight);
            if (ballonViewFrame.size.width<minimumMessageWidth)
            {
                ballonViewFrame.size.width = minimumMessageWidth;
            }
            ballonViewFrame.size.height = ballonViewFrame.size.height+20;
            messagetimeLabelframe = CGRectMake(textMarginHorizontal+10.0f, ballonViewFrame.origin.y + ballonViewFrame.size.height-25, ballonViewFrame.size.width-5, 20);

            [self.messagetimeLabel setTextAlignment:NSTextAlignmentRight];
            [self.timeLabel addSubview:firstview];
            [self.timeLabel addSubview:secondview];

            self.backgroundImage.image = [UIImage imageNamed:@"balloontopwhite.png"];
            [self.balloonView setBackgroundColor:whitecolor];
            [self.messageLabel setTextColor:filterHeadercolor];
            [self.timeLabel setTextAlignment:NSTextAlignmentCenter];
        }
    }
    else if([self.type isEqual:@"about"]){
        if(typMsgSize.height+dateHeight+10>80)
        {
            ballonViewFrame = CGRectMake(0,5, delegate.windowWidth, titleSize.height + (2*textMarginVertical)+typMsgSize.height+dateHeight+10);
        }else{
            ballonViewFrame = CGRectMake(0,5, delegate.windowWidth, titleSize.height + (2*textMarginVertical)+80);
        }
        titlelabelFrame = CGRectMake(10.0f, ballonViewFrame.origin.y + textMarginVertical, delegate.windowWidth-20, titleSize.height);
        avatarImageFrame = CGRectMake(10, ballonViewFrame.origin.y + textMarginVertical+titleSize.height+5, 70.0f, 70.0f);
        messageLabelFrame = CGRectMake(90, ballonViewFrame.origin.y + textMarginVertical+titleSize.height+5, typMsgSize.width, typMsgSize.height);
        
        timeLabelFrame = CGRectMake(90,ballonViewFrame.origin.y + textMarginVertical+titleSize.height+typMsgSize.height+10,self.cellwindowWidth, dateHeight);
        
        messagetimeLabelframe = CGRectMake(10, ballonViewFrame.origin.y + ballonViewFrame.size.height+5, 65, 20);

//        [self.timeLabel addSubview:firstview];
//        [self.timeLabel addSubview:secondview];
        [firstview setHidden:YES];
        [secondview setHidden:YES];
        if([delegate.languageSelected isEqualToString:@"Arabic"])
        {
            [self.titleLabel setTextAlignment:NSTextAlignmentRight];
            avatarImageFrame = CGRectMake(delegate.windowWidth-80.0f, ballonViewFrame.origin.y + textMarginVertical+titleSize.height+5, 70.0f, 70.0f);
            messageLabelFrame = CGRectMake(delegate.windowWidth-90-typMsgSize.width, ballonViewFrame.origin.y + textMarginVertical+titleSize.height+5, typMsgSize.width, typMsgSize.height);
            timeLabelFrame = CGRectMake(delegate.windowWidth-90-200,ballonViewFrame.origin.y + textMarginVertical+titleSize.height+typMsgSize.height+10,200, dateHeight);
            [self.timeLabel setTextAlignment:NSTextAlignmentRight];
        }
        else
        {
            [self.titleLabel setTextAlignment:NSTextAlignmentLeft];
            [self.timeLabel setTextAlignment:NSTextAlignmentLeft];

        }
        
        [self.balloonView setBackgroundColor:whitecolor];
        [self.timeLabel setHidden:NO];
    }
    else if([self.type isEqual:@"offer"])
    {
        [self.messagetimeLabel setHidden:YES];
        if (self.sent == YES)
        {
        if(typMsgSize.height+dateHeight+40>80)
        {
            if ([self.offerStatus isEqualToString:@"sendreceive"])
            {
                ballonViewFrame = CGRectMake(55,5, delegate.windowWidth-75, titleSize.height + (2*textMarginVertical)+typMsgSize.height+dateHeight+30);
                topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,5, 10, 14);
            }
            
        }
        else
        {
            if ([self.offerStatus isEqualToString:@"sendreceive"])
            {
                ballonViewFrame = CGRectMake(55,5, delegate.windowWidth-75, titleSize.height + (2*textMarginVertical)+80);
                topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,5, 10, 14);
            }
           

        }
            self.backgroundImage.image = [[UIImage imageNamed:@"balloontopblue.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            [self.backgroundImage setTintColor:Appgreencolor];
            if (self.item_status==0)
            {
                ballonViewFrame = CGRectMake(75,5, delegate.windowWidth-95, 70);
                topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,5, 10, 14);
                
                deleteImageFrame = CGRectMake(10, 15, 40, 40) ;
                deleteLblFrame = CGRectMake(60, 20, delegate.windowWidth-120, 30);
                
                self.backgroundImage.image = [[UIImage imageNamed:@"balloontopblue.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
                [self.backgroundImage setTintColor:declineColor];
                [self.balloonView setBackgroundColor:declineColor];
            }
            else
            {
                [self.balloonView setBackgroundColor:AppThemeColor];         }
        }
        else
        {
            if(typMsgSize.height+dateHeight+40>80)
            {
                if ([self.offerStatus isEqualToString:@"sendreceive"])
                {
                ballonViewFrame = CGRectMake(20,5, delegate.windowWidth-34, titleSize.height + (2*textMarginVertical)+typMsgSize.height+dateHeight+35);
                topview = CGRectMake(12,5, 10, 14);
                }
            }
            else
            {
                if ([self.offerStatus isEqualToString:@"sendreceive"])
                {
                topview = CGRectMake(12,5, 10, 14);
                ballonViewFrame = CGRectMake(20,5, delegate.windowWidth-75, titleSize.height + (2*textMarginVertical)+80);
                }
            }
            self.backgroundImage.image = [[UIImage imageNamed:@"balloontopwhite.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
            [self.backgroundImage setTintColor:Appgreencolor];
            
            if (self.item_status==0)
            {
                topview = CGRectMake(12,5, 10, 14);
                ballonViewFrame = CGRectMake(20,5, delegate.windowWidth-95, 70);
                self.backgroundImage.image = [UIImage imageNamed:@"balloontopwhite.png"];
                deleteImageFrame = CGRectMake(10, 15, 40, 40) ;
                deleteLblFrame = CGRectMake(60, 20, delegate.windowWidth-120, 30);
                
                [self.balloonView setBackgroundColor:whitecolor];
                [self.messageLabel setTextColor:filterHeadercolor];       }
            else
            {
                [self.balloonView setBackgroundColor:AppThemeColor];
            }

        }
        
        if ([self.offerStatus isEqualToString:@"sendreceive"]&&self.offer_type==0&&self.item_status==1)
        {
            if(self.sent == NO)
            {
                buttonViewFrame = CGRectMake(ballonViewFrame.origin.x, ballonViewFrame.size.height+ballonViewFrame.origin.y, ballonViewFrame.size.width, 40);
                acceptBtnFrame = CGRectMake(0, 0, (buttonViewFrame.size.width/2)-2, 40);
                declineBtnFrame = CGRectMake(acceptBtnFrame.size.width+2, 0, (buttonViewFrame.size.width/2), 40);
            }
        }
        if ([self.offerStatus isEqualToString:@"accept"]&&offer_type==1&&self.item_status==1)
        {
            float Viewwidth = 210;
            if (self.sent==YES&&self.buyNow_Status==1)
            {
                acceptViewFrame = CGRectMake((delegate.windowWidth-Viewwidth)/2, 10, Viewwidth, 125);
            }
            else
            {
                acceptViewFrame = CGRectMake((delegate.windowWidth-Viewwidth)/2, 10, Viewwidth, 80);
            }
            
            
            if (self.sent==YES&&self.buyNow_Status==1)
            {
                if(delegate.buynowModuleFlag){
                if([delegate.languageSelected isEqualToString:@"Arabic"])
                {
                    buynowBtnFrame = CGRectMake(40, 75, 100, 40);
                    [self.acceptView addSubview:self.offerBuyNowBtn];
                }
                else
                {
                    buynowBtnFrame = CGRectMake(70, 75, 100, 40);
                    [self.acceptView addSubview:self.offerBuyNowBtn];
                }
                }

            }
            if([delegate.languageSelected isEqualToString:@"Arabic"])
            {
                acceptProductImageFrame = CGRectMake(acceptViewFrame.size.width-60, 10, 50, 50);
                acceptImageFrame = CGRectMake(acceptViewFrame.size.width-85, 10, 15, 15);
                acceptTitleFrame = CGRectMake(acceptImageFrame.origin.x-125, 10, 120, 15);
                acceptPriceFrame = CGRectMake(acceptImageFrame.origin.x-125, acceptTitleFrame.origin.y+acceptTitleFrame.size.height+10, 120, 15);
                acceptTimeFrame = CGRectMake(acceptImageFrame.origin.x-125, acceptPriceFrame.origin.y+acceptPriceFrame.size.height+5, 120, 10);

                [self.acceptTitleLbl setTextAlignment:NSTextAlignmentRight];
                [self.acceptPriceLbl setTextAlignment:NSTextAlignmentRight];
                [self.acceptTimeLbl setTextAlignment:NSTextAlignmentRight];
            }
            else
            {
                acceptProductImageFrame = CGRectMake(10, 10, 50, 50);
                acceptImageFrame = CGRectMake(70, 10, 15, 15);
                acceptTitleFrame = CGRectMake(90, 10, 120, 15);
                acceptPriceFrame = CGRectMake(70, acceptTitleFrame.origin.y+acceptTitleFrame.size.height+10, 120, 15);
                acceptTimeFrame = CGRectMake(70, acceptPriceFrame.origin.y+acceptPriceFrame.size.height+5, 120, 10);
                [self.acceptTitleLbl setTextAlignment:NSTextAlignmentLeft];
                [self.acceptTitleLbl setTextAlignment:NSTextAlignmentLeft];
                [self.acceptTitleLbl setTextAlignment:NSTextAlignmentLeft];

            }
            
            [self.acceptView setBackgroundColor:whitecolor];
            [self.acceptView addSubview:self.accept_proImage];
            [self.acceptView addSubview:self.acceptTitleLbl];
            [self.acceptView addSubview:self.acceptImage];
            [self.acceptView addSubview:self.acceptPriceLbl];
            [self.acceptView addSubview:self.acceptTimeLbl];
        }
        if ([self.offerStatus isEqualToString:@"decline"]&&offer_type==2&&self.item_status==1)
        {
            float Viewwidth = 210;
            declineViewFrame = CGRectMake((delegate.windowWidth-Viewwidth)/2, 10, Viewwidth, 80);

            if([delegate.languageSelected isEqualToString:@"Arabic"])
            {
                declineProductImageFrame = CGRectMake(declineViewFrame.size.width-60, 10, 50, 50);
                declineImageFrame = CGRectMake(declineProductImageFrame.origin.x-25, 10, 15, 15);
                declineTitleFrame = CGRectMake(declineImageFrame.origin.x-125, 10, 120, 15);
                declinePriceFrame = CGRectMake(declineImageFrame.origin.x-125, declineTitleFrame.origin.y+declineTitleFrame.size.height+10, 120, 15);
                declineTimeFrame = CGRectMake(declineImageFrame.origin.x-125, declinePriceFrame.origin.y+declinePriceFrame.size.height+5, 120, 10);
                
                [self.declineTimeLbl setTextAlignment:NSTextAlignmentRight];
                [self.declinePriceLbl setTextAlignment:NSTextAlignmentRight];
                [self.declineTitleLbl setTextAlignment:NSTextAlignmentRight];
            }
            else
            {
                declineProductImageFrame = CGRectMake(10, 10, 50, 50);
                declineImageFrame = CGRectMake(70, 10, 15, 15);
                declineTitleFrame = CGRectMake(90, 10, 120, 15);
                declinePriceFrame = CGRectMake(70, declineTitleFrame.origin.y+declineTitleFrame.size.height+10, 120, 15);
                declineTimeFrame = CGRectMake(70, declinePriceFrame.origin.y+declinePriceFrame.size.height+5, 120, 10);
                [self.declineTimeLbl setTextAlignment:NSTextAlignmentLeft];
                [self.declinePriceLbl setTextAlignment:NSTextAlignmentLeft];
                [self.declineTitleLbl setTextAlignment:NSTextAlignmentLeft];
            }
            
            [self.declineView setBackgroundColor:whitecolor];
            [self.declineView addSubview:self.decline_proImage];
            [self.declineView addSubview:self.declineTitleLbl];
            [self.declineView addSubview:self.declineImage];
            [self.declineView addSubview:self.declinePriceLbl];
            [self.declineView addSubview:self.declineTimeLbl];
        }

        

        if ([self.offerStatus isEqualToString:@"sendreceive"]&&self.item_status==1)
        {
            
            if([delegate.languageSelected isEqualToString:@"Arabic"])
            {
                if(self.sent)
                {
                    avatarImageFrame = CGRectMake(ballonViewFrame.size.width-30, ballonViewFrame.origin.y + textMarginVertical+titleSize.height+5, 70.0f, 70.0f);
                    titlelabelFrame = CGRectMake(ballonViewFrame.origin.x, ballonViewFrame.origin.y + textMarginVertical, ballonViewFrame.size.width-10, titleSize.height);
                    timeLabelFrame = CGRectMake(self.cellwindowWidth-avatarImageFrame.origin.x+18,ballonViewFrame.origin.y + textMarginVertical+titleSize.height+typMsgSize.height+35,135, dateHeight);
                    [self.timeLabel setTextAlignment:NSTextAlignmentRight];

                }
                else
                {
                  avatarImageFrame = CGRectMake(ballonViewFrame.size.width-60, ballonViewFrame.origin.y + textMarginVertical+titleSize.height+5, 70.0f, 70.0f);
                    titlelabelFrame = CGRectMake(ballonViewFrame.origin.x, ballonViewFrame.origin.y + textMarginVertical, avatarImageFrame.size.width+avatarImageFrame.origin.x-20, titleSize.height);
                    timeLabelFrame = CGRectMake(self.cellwindowWidth-avatarImageFrame.origin.x+15,ballonViewFrame.origin.y + textMarginVertical+titleSize.height+typMsgSize.height+35,self.cellwindowWidth, dateHeight);


                }

                
                priceLabelFrame= CGRectMake(avatarImageFrame.origin.x-priceLabel.intrinsicContentSize.width-30, ballonViewFrame.origin.y + textMarginVertical+titleSize.height+5, priceLabel.intrinsicContentSize.width+20, 20);
                
                messageLabelFrame = CGRectMake(avatarImageFrame.origin.x-typMsgSize.width-10,  ballonViewFrame.origin.y + textMarginVertical+titleSize.height+30, typMsgSize.width, typMsgSize.height);
                
                [self.titleLabel setTextAlignment:NSTextAlignmentRight];
                [self.messageLabel setTextAlignment:NSTextAlignmentRight];
                 [self.timeLabel setTextAlignment:NSTextAlignmentRight];

            }
            else
            {
                titlelabelFrame = CGRectMake(ballonViewFrame.origin.x+10, ballonViewFrame.origin.y + textMarginVertical, delegate.windowWidth-20, titleSize.height);
                
                avatarImageFrame = CGRectMake(ballonViewFrame.origin.x+10, ballonViewFrame.origin.y + textMarginVertical+titleSize.height+5, 70.0f, 70.0f);
                
                priceLabelFrame= CGRectMake(avatarImageFrame.origin.x+avatarImageFrame.size.width+10, ballonViewFrame.origin.y + textMarginVertical+titleSize.height+5, priceLabel.intrinsicContentSize.width+20, 20);
                
                messageLabelFrame = CGRectMake(avatarImageFrame.origin.x+avatarImageFrame.size.width+10,  ballonViewFrame.origin.y + textMarginVertical+titleSize.height+30, typMsgSize.width, typMsgSize.height);
                
                timeLabelFrame = CGRectMake(avatarImageFrame.origin.x+avatarImageFrame.size.width+10,ballonViewFrame.origin.y + textMarginVertical+titleSize.height+typMsgSize.height+35,self.cellwindowWidth, dateHeight);
                [self.titleLabel setTextAlignment:NSTextAlignmentLeft];
                [self.messageLabel setTextAlignment:NSTextAlignmentLeft];
                [self.timeLabel setTextAlignment:NSTextAlignmentLeft];
            }
            messagetimeLabelframe = CGRectMake(10,  messageLabelFrame.origin.y + typMsgSize.height+40, 65, 20);

        }
        
        if (self.item_status==0)
        {
            [self.deleteProImage setBackgroundColor:clearcolor];
            [self.deletProLbl setText:@"Product is removed"];
            [self.balloonView addSubview:self.deletProLbl];
            [self.balloonView addSubview:self.deleteProImage];
            if (!sent)
            {
                [self.deletProLbl setTextColor:filterHeadercolor];
                [self.deleteProImage setImage:[UIImage imageNamed:@"delete_dark.png"]];
            }
            else
            {
                [self.deletProLbl setTextColor:whitecolor];
                [self.deleteProImage setImage:[UIImage imageNamed:@"delete_white.png"]];
            }
        }
        
       


        
//        [self.timeLabel addSubview:firstview];
//        [self.timeLabel addSubview:secondview];
        
        
        

        [firstview setHidden:YES];
        [secondview setHidden:YES];
        
        [self.priceLabel setBackgroundColor:whitecolor];
        [self.priceLabel setTextColor:Appgreencolor];
        [self.messageLabel setTextColor:whitecolor];
        [self.titleLabel setTextColor:whitecolor];
       // [self.timeLabel setTextAlignment:NSTextAlignmentLeft];
        [self.timeLabel setTextColor:whitecolor];
        [self.timeLabel setHidden:NO];
     }
    else if([self.type isEqual:@"image"] || [self.type isEqual:@"share_location"])
    {
        [self.messagetimeLabel setTextColor:whitecolor];
        [self.messagetimeLabel setTextAlignment:NSTextAlignmentCenter];
        self.messagetimeLabel.shadowColor = [UIColor grayColor];
        self.messagetimeLabel.shadowOffset = CGSizeMake(0,1);
       

        if (self.sent == YES)
        {
        
        if (self.showTime)
        {
            ballonViewFrame = CGRectMake(55,25, delegate.windowWidth-75, 170);
            timeLabelFrame = CGRectMake(0,5,delegate.windowWidth, dateHeight);
            topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,25, 10, 14);
            messagetimeLabelframe = CGRectMake(65, ballonViewFrame.size.height, 65, 20);

            [self.timeLabel setHidden:NO];
        }
        else
        {
            ballonViewFrame = CGRectMake(55,5, delegate.windowWidth-75, 170);
            topview = CGRectMake(ballonViewFrame.origin.x+ballonViewFrame.size.width-3,5, 10, 14);
            messagetimeLabelframe = CGRectMake(65, ballonViewFrame.size.height-20, 65, 20);


            [self.timeLabel setHidden:YES];
        }
        ChatImageFrame = CGRectMake(5,  5, ballonViewFrame.size.width-10, ballonViewFrame.size.height-10);

        [firstview setHidden:YES];
        [secondview setHidden:YES];
        
        self.backgroundImage.image = [[UIImage imageNamed:@"balloontopblue.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        [self.backgroundImage setTintColor:declineColor];
        [self.balloonView setBackgroundColor:declineColor];//chatBGBlue
            [self.timeLabel setTextAlignment:NSTextAlignmentCenter];
        }
        else
        {
            if (self.showTime)
            {
                ballonViewFrame = CGRectMake(20,25, delegate.windowWidth-75, 170);
                timeLabelFrame = CGRectMake(0,5,delegate.windowWidth, dateHeight);
                topview = CGRectMake(12,25, 10, 14);
                messagetimeLabelframe = CGRectMake(ballonViewFrame.size.width-50, ballonViewFrame.size.height, 65, 20);

                [self.timeLabel setHidden:NO];
            }
            else
            {
                ballonViewFrame = CGRectMake(20,5, delegate.windowWidth-75, 170);
                timeLabelFrame = CGRectMake(0,ballonViewFrame.origin.y+ballonViewFrame.size.height+4,delegate.windowWidth, dateHeight);
                topview = CGRectMake(12,5, 10, 14);
                messagetimeLabelframe = CGRectMake(ballonViewFrame.size.width-50, ballonViewFrame.size.height-20, 65, 20);
                [self.timeLabel setHidden:YES];
            }
            
            ChatImageFrame = CGRectMake(5, 5, ballonViewFrame.size.width-10, ballonViewFrame.size.height-10);

            //        timeLabelFrame = CGRectMake(25, (textSize.height + 2*textMarginVertical),self.cellwindowWidth, dateHeight);
            [self.messageLabel setHighlighted:YES];
            [self.timeLabel addSubview:firstview];
            [self.timeLabel addSubview:secondview];
            self.backgroundImage.image = [UIImage imageNamed:@"balloontopwhite.png"];
            [self.balloonView setBackgroundColor:whitecolor];
            [self.messageLabel setTextColor:filterHeadercolor];
            [self.timeLabel setTextAlignment:NSTextAlignmentCenter];
        }

        [self.balloonView addSubview:self.ChatImageView];
        [self.balloonView addSubview:self.loadBG];
        [self.balloonView addSubview:self.imageLoader];
        
    }
    
    
    
    /*Sets the pre-initialized frames  for the balloonView and messageView.*/
    self.balloonView.frame = ballonViewFrame;
    self.backgroundImage.frame = topview;
    [balloonView setContentMode:UIViewContentModeScaleAspectFill];
    balloonView.layer.cornerRadius=3;
    balloonView.layer.masksToBounds=YES;
    self.messageLabel.frame = messageLabelFrame;
    self.messagetimeLabel.frame = messagetimeLabelframe;
    self.titleLabel.frame = titlelabelFrame;
    self.priceLabel.frame = priceLabelFrame;
    self.ChatImageView.frame = ChatImageFrame;
    self.loadBG.frame = ChatImageFrame;
    loaderFrame = CGRectMake((ChatImageFrame.size
                              .width-10)/2, (ChatImageView.frame.size.height-10)/2, 20, 20);
    self.acceptTimeLbl.frame = acceptTimeFrame;
    self.acceptTitleLbl.frame = acceptTitleFrame;
    self.acceptPriceLbl.frame = acceptPriceFrame;
    self.acceptImage.frame = acceptImageFrame;
    self.accept_proImage.frame = acceptProductImageFrame;
    self.offerBuyNowBtn.frame = buynowBtnFrame;
    
    self.declineView.frame = declineViewFrame;
    self.declineTitleLbl.frame = declineTitleFrame;
    self.declineImage.frame = declineImageFrame;
    self.declinePriceLbl.frame = declinePriceFrame;
    self.declineTimeLbl.frame = declineTimeFrame;
    self.decline_proImage.frame = declineProductImageFrame;
    
    self.imageLoader.frame = loaderFrame;
    self.buttonView.frame = buttonViewFrame;
    self.acceptBtn.frame = acceptBtnFrame;
    self.declineBtn.frame = declineBtnFrame;
    self.deleteProImage.frame = deleteImageFrame;
    self.deletProLbl.frame = deleteLblFrame;
    /*If shown (and loaded), sets the frame for the avatarImageView*/
    //    if (!self.sent) {
    self.avatarImageView.frame = avatarImageFrame;
    //    }
    [self.ChatImageView.layer setCornerRadius:3.0f];
    [self.ChatImageView.layer setMasksToBounds:YES];
    [self.avatarImageView.layer setCornerRadius:3.0f];
    [self.accept_proImage.layer setCornerRadius:3.0f];
    [self.decline_proImage.layer setCornerRadius:3.0f];
    [self.avatarImageView.layer setMasksToBounds:YES];
    
    self.acceptView.frame = acceptViewFrame;
    
    
    /*If there is next for the timeLabel, sets the frame of the timeLabel.*/
    if (self.timeLabel.text != nil) {
        self.timeLabel.frame = timeLabelFrame;
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
	/*Selecting a UIMessagingCell will cause its subviews to be re-layouted. This process will not be animated! So handing animated = YES to this method will do nothing.*/
    [super setSelected:selected animated:NO];
    
    [self setNeedsLayout];
    
    /*Furthermore, the cell becomes first responder when selected.*/
    if (selected == YES) {
        [self becomeFirstResponder];
    } else {
        [self resignFirstResponder];
    }
}

-(void)setHighlighted:(BOOL)highlighted animated:(BOOL)animated {

}

-(void)setEditing:(BOOL)editing animated:(BOOL)animated {
	
}

#pragma mark -
#pragma mark UIGestureRecognizer-Handling

- (void)handleLongPress:(UILongPressGestureRecognizer *)longPressRecognizer {
    /*When a LongPress is recognized, the copy-menu will be displayed.*/
    if (longPressRecognizer.state != UIGestureRecognizerStateBegan) {
        return;
    }
    
    if ([self becomeFirstResponder] == NO) {
        return;
    }
    
    UIMenuController * menu = [UIMenuController sharedMenuController];
    [menu setTargetRect:self.backgroundImage.frame inView:self];
    [menu setTargetRect:self.balloonView.frame inView:self];

    [menu setMenuVisible:YES animated:YES];
}

-(BOOL)canBecomeFirstResponder {
    /*This cell can become first-responder*/
    return YES;
}

-(BOOL)canPerformAction:(SEL)action withSender:(id)sender{
    /*Allows the copy-Action on this cell.*/
    if (action == @selector(copy:)) {
        return YES;
    } else {
        return [super canPerformAction:action withSender:sender];
    }
}

-(void)copy:(id)sender {
    /**Copys the messageString to the clipboard.*/
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    [pasteboard setString:self.messageLabel.text];
}





@end


