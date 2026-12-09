-- PEGASO (stella C): sbatte forte le ali e sale altissimo lasciando sbuffi di nuvola dietro di se'.
-- Si ferma sopra il nemico ("HIIIH!"): sotto di lui un cerchio celeste si stringe (l'avviso). Poi
-- scende in PICCHIATA con gli zoccoli che lampeggiano d'oro e atterra di colpo: un anello di nuvole si
-- allarga e fa rimbalzare in aria chi c'e' intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(245, 250, 255)
	local GOLD = Color3.fromRGB(255, 215, 90)

	local function flap(model, n, dur)
		for i = 0, n - 1 do
			G.after(i * dur, function()
				if model.Parent then
					S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(50)), dur * 0.5)
					S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(-50)), dur * 0.5)
				end
			end, "ali")
			G.after(i * dur + dur * 0.5, function()
				if model.Parent then
					S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(-30)), dur * 0.5)
					S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(30)), dur * 0.5)
				end
			end, "ali")
		end
	end

	local function dive(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		S.hold(me, 3)
		local hover0 = me.hover or 0
		local from = me.pos
		local tp = S.ground(G.pos(t))
		flap(model, 4, 0.3)
		S.say(model, "FLAP FLAP!", CLOUD, 0.6)
		-- 1) sale e si porta sopra il nemico, con le nuvolette
		S.anim(1, function(a)
			if not me.alive then
				return
			end
			me.pos = S.ground(from:Lerp(tp, a))
			me.hover = hover0 + (18 - hover0) * S.ease.out(a)
			me.facing = G.flatDir(from, tp)
			if math.random() < 0.35 then
				local puff = S.part({ shape = "Ball", size = Vector3.new(2, 1.4, 2), cf = CFrame.new(me.pos + UP * me.hover), color = CLOUD, transp = 0.2, life = 1.2 })
				S.fade(puff, 1)
			end
		end)
		S.warn(tp, 4.5, 1.6, Color3.fromRGB(150, 210, 255))
		S.seq({
			{ 1.1, function()
				if me.alive and model.Parent then
					S.say(model, "HIIIH!", GOLD, 0.6)
					S.pose(model, "LegFL", CFrame.Angles(math.rad(-50), 0, 0), 0.2)
					S.pose(model, "LegFR", CFrame.Angles(math.rad(-50), 0, 0), 0.2)
				end
			end },
			-- 2) picchiata con gli zoccoli d'oro
			{ 1.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local h0 = me.hover
				S.show("sparkle", me.pos + UP * h0, { c = c, n = 10 })
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = tp
						me.hover = h0 * (1 - a * a)
					end
				end, function()
					me.hover = hover0
					if model.Parent then
						S.pose(model, "LegFL", CFrame.new(), 0.2)
						S.pose(model, "LegFR", CFrame.new(), 0.2)
					end
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.flash(tp, c, 6)
					S.fx("quake", { pos = tp, r = 8 })
					S.hit(me, tp + UP * 1.5, 4.5, 11 * k, { knock = 30, up = 40, fx = item.fx, bag = rec })
					S.show("label", tp + UP * 5, { tx = "TA-TUM!", c = c })
					-- anello di nuvole che rimbalza
					local puffs = {}
					for i = 1, 6 do
						puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.6, 2.4), color = CLOUD, transp = 0.15, life = 1.2 })
					end
					local bounced = {}
					S.anim(0.7, function(a)
						for i = 1, 6 do
							local ang = (i / 6) * math.pi * 2
							puffs[i].CFrame = CFrame.new(tp + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (2 + a * 7) + UP * 0.8)
						end
						for _, e in ipairs(G.targets(me.team, tp + UP * 1.5, 2 + a * 7)) do
							if not bounced[e.u] then
								bounced[e.u] = true
								G.knock(e.u, UP * 50 + G.flatDir(tp, G.pos(e.u)) * 20)
							end
						end
					end, function()
						for i = 1, 6 do
							S.fade(puffs[i], 0.3)
						end
					end)
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 2.8,
				fn = function(me, t)
					return dive(me, t, rec)
				end,
			}
		end,
	}
end
