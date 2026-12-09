-- LIMOUSINE (stella D): la limousine si ferma, i fari disegnano la corsia (avviso) e "FATE LARGO!": la
-- carrozzeria si ALLUNGA in avanti, pezzo dopo pezzo, come un telescopio nero e lucido, e travolge chi c'e'
-- davanti. Poi a meta' si apre una portiera e srotola un tappeto rosso verso il nemico (avviso sul tappeto):
-- chi ci sta sopra scivola via di lato tra i flash dei fotografi. Infine la limousine torna corta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(20, 20, 24)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local CARPET = Color3.fromRGB(200, 20, 40)
	local GOLD = Color3.fromRGB(255, 215, 90)

	local function stretch(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local body = cols[1] or BLACK
		local trim = cols[2] or SILVER
		local c = G.fxColor(item.fx, GOLD)
		S.hold(me, 3.6)
		local base = S.ground(me.pos)
		local dir = G.flatDir(base, G.pos(t))
		local side = Vector3.new(-dir.Z, 0, dir.X)
		me.facing = dir
		local len = math.clamp((Vector3.new(G.pos(t).X, base.Y, G.pos(t).Z) - base).Magnitude + 4, 10, 24)
		local from = base + dir * 3
		local goal = from + dir * len
		for i = 1, 4 do
			S.warn(S.ground(from:Lerp(goal, i / 4)), 2.6, 0.7, c)
		end
		S.say(model, "FATE LARGO!", trim, 0.9)
		local segs = {}
		local n = 6
		local segLen = len / n
		local nose
		local doorPart
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- la carrozzeria si allunga
				nose = S.part({ size = Vector3.new(3.4, 1.6, 1.4), color = trim, mat = "Metal", life = 3.2 })
				local seen = {}
				local prev = from
				S.anim(0.6, function(a)
					if not me.alive then
						return
					end
					local tip = from:Lerp(goal, a)
					local want = math.min(n, math.floor(a * n + 0.999))
					while #segs < want do
						local i = #segs + 1
						local mid = from + dir * (segLen * (i - 0.5))
						segs[i] = S.part({ size = Vector3.new(3.2, 2.2, segLen + 0.1), cf = CFrame.lookAt(mid + UP * 1.5, mid + UP * 1.5 + dir), color = body, mat = "Glass", life = 3.2 })
					end
					if nose.Parent then
						nose.CFrame = CFrame.lookAt(tip + UP * 1.2, tip + UP * 1.2 + dir)
					end
					local got = S.sweep(me, prev + UP * 1.5, tip + UP * 1.5, 2.2, 9 * k, { knock = 50, up = 20, fx = item.fx, bag = rec }, seen)
					for g = 1, #got do
						S.show("label", got[g], { tx = "PRECEDENZA!", c = trim })
					end
					prev = tip
				end)
			end },
			{ 1.4, function()
				if not (me.alive and S.alive(rec) and t.alive) then
					return
				end
				-- portiera a meta' e tappeto rosso verso il nemico
				local mid = from + dir * (len * 0.5)
				local sgn = (G.pos(t) - mid):Dot(side) >= 0 and 1 or -1
				local sd = side * sgn
				local hinge = mid + sd * 1.7 + UP * 1.5 - dir * 1.2
				doorPart = S.part({ size = Vector3.new(0.25, 1.9, 2.4), color = body, mat = "Glass", life = 2 })
				S.anim(0.3, function(a)
					if doorPart.Parent then
						local ang = a * math.rad(80)
						local d = (dir * math.cos(ang) + sd * math.sin(ang)).Unit
						doorPart.CFrame = CFrame.lookAt(hinge + d * 1.2, hinge + d * 2)
					end
				end)
				local c0 = S.ground(mid + sd * 2)
				local c1 = S.ground(mid + sd * 14)
				for i = 1, 3 do
					S.warn(S.ground(c0:Lerp(c1, i / 3)), 2.6, 0.7, CARPET)
				end
				local rug = S.part({ size = Vector3.new(2.8, 0.1, 0.2), color = CARPET, mat = "Fabric", life = 2.2 })
				S.anim(0.5, function(a)
					if rug.Parent then
						local l = 12 * S.ease.out(a) + 0.2
						rug.Size = Vector3.new(2.8, 0.1, l)
						rug.CFrame = CFrame.lookAt(c0 + sd * (l / 2) + UP * 0.06, c0 + sd * (l + 1) + UP * 0.06)
					end
				end)
				S.say(mid + UP * 5, "PREGO, SI ACCOMODI", GOLD, 1.2)
				S.seq({ { 0.7, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					local seen = {}
					for i = 0, 3 do
						local list = S.targets(me.team, c0:Lerp(c1, i / 3), 2.6)
						for q = 1, #list do
							local o = list[q].u
							if not seen[o] then
								seen[o] = true
								S.hitOne(me, o, 6 * k, { knock = 0, fx = item.fx, bag = rec })
								G.knock(o, sd * 85 + UP * 15)
								S.show("label", o, { tx = "SCIVOLONE!", c = CARPET })
							end
						end
					end
					S.show("flash", c1, { c = Color3.new(1, 1, 1), r = 10 })
					S.show("sparkle", c0:Lerp(c1, 0.5) + UP * 2, { c = GOLD, n = 10 })
					local o = S.owner(rec)
					if o and o.alive then
						S.say(o.model, "VIP!", GOLD, 0.9)
					end
				end } })
			end },
			{ 2.9, function()
				for i = 1, #segs do
					if segs[i].Parent then
						S.fade(segs[i], 0.3)
					end
				end
				if nose and nose.Parent then
					S.fade(nose, 0.3)
				end
				if doorPart and doorPart.Parent then
					S.fade(doorPart, 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 24,
				pause = 3.6,
				fn = function(me, t)
					return stretch(me, t, rec)
				end,
			}
		end,
	}
end
