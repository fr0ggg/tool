-- DRAGO SCHELETRO (stella D, creatura): ogni tanto il drago di ossa si ferma in aria, sbatte le ali e
-- batte i denti "CLACK CLACK!" mentre sotto il nemico si accende un cerchio verde spettrale. Poi si smonta:
-- il drago sparisce e dieci ossa volano a fare la ronda sopra il cerchio girando; cadono tutte insieme
-- come pioggia ("TOC TOC TOC!") e rubano vita. Le ossa tornano su, il drago si ricompone ("...CLACK.")
-- e spalanca le fauci in uno sbuffo di fiamma verde a ventaglio (con il suo avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(235, 228, 205)
	local GHOST = Color3.fromRGB(90, 255, 140)

	local function setHidden(list, model, hide)
		if hide then
			for _, d in ipairs(model:GetDescendants()) do
				if d:IsA("BasePart") and d.Transparency < 1 then
					list[#list + 1] = { d, d.Transparency }
					d.Transparency = 1
				end
			end
		else
			for i = 1, #list do
				if list[i][1].Parent then
					list[i][1].Transparency = list[i][2]
				end
			end
		end
	end

	local function rain(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GHOST)
		local bone = item.colors[1] or BONE
		local R = math.clamp(6 * (item.size or 1), 5, 9)
		S.hold(me, 3.4)
		local tp = S.ground(G.pos(t))
		local fdir = G.flatDir(me.pos, tp)
		me.facing = fdir
		S.say(model, "CLACK CLACK!", bone, 0.8)
		S.pose(model, "WingL", CFrame.Angles(0, 0, 0.8), 0.25)
		S.pose(model, "WingR", CFrame.Angles(0, 0, -0.8), 0.25)
		S.pose(model, "Jaw", CFrame.Angles(0.5, 0, 0), 0.15)
		S.warn(tp, R, 1.3, c)
		S.show("spot", tp, { c = c, r = R, dur = 1.3 })
		local hidden = {}
		local bones = {}
		S.seq({
			-- 1) si smonta: le ossa fanno la ronda sopra il cerchio
			{ 0.5, function()
				if not (model.Parent and S.alive(rec)) then
					return
				end
				local from = S.cf(model).Position
				setHidden(hidden, model, true)
				S.fx("poof", { pos = from, r = 4, c = c })
				for i = 1, 10 do
					bones[i] = S.part({ size = Vector3.new(0.5, 2.2, 0.5), color = bone, life = 2.6 })
				end
				S.anim(0.8, function(a)
					for i = 1, 10 do
						local ang = i * 0.628 + a * 6
						local ring = tp + UP * 10 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (R * 0.7)
						bones[i].CFrame = CFrame.new(from:Lerp(ring, S.ease.out(a))) * CFrame.Angles(a * 9 + i, i, 0)
					end
				end)
			end },
			-- 2) pioggia di ossa
			{ 1.3, function()
				if not (me.alive and S.alive(rec) and bones[1]) then
					return
				end
				local starts = {}
				for i = 1, 10 do
					starts[i] = bones[i].Position
				end
				S.anim(0.2, function(a)
					for i = 1, 10 do
						bones[i].CFrame = CFrame.new(starts[i]:Lerp(S.ground(starts[i]) + UP * 0.5, a)) * CFrame.Angles(0.3 * i, i, 0)
					end
				end)
				S.say(tp + UP * 3, "TOC TOC TOC!", bone, 0.8)
				S.fx("thud", { pos = tp, r = R })
				S.hit(me, tp, R, 7 * k, { knock = 18, fx = item.fx, bag = rec })
			end },
			-- 3) si ricompone e sbuffa fiamma verde
			{ 1.9, function()
				local home = model.Parent and S.cf(model).Position or tp
				for i = 1, 10 do
					if bones[i] then
						S.fly(bones[i], bones[i].Position, home, 0.45, 4, function()
							S.remove(bones[i])
						end, 2)
					end
				end
			end },
			{ 2.4, function()
				if not (model.Parent and me.alive and S.alive(rec)) then
					return
				end
				setHidden(hidden, model, false)
				S.say(model, "...CLACK.", bone, 0.6)
				S.pose(model, "Jaw", CFrame.Angles(0.8, 0, 0), 0.2)
				S.warn(S.ground(me.pos + fdir * 7), 5, 0.6, c)
			end },
			{ 3, function()
				if not (model.Parent and me.alive and S.alive(rec)) then
					return
				end
				local from = S.cf(model).Position
				S.fx("cone", { c = c, dir = fdir, from = from, range = 14 })
				S.cone(me, S.ground(me.pos), fdir, 14, 45, 4 * k, { knock = 10, fx = item.fx, bag = rec })
				S.pose(model, "Jaw", CFrame.new(), 0.3)
				S.pose(model, "WingL", CFrame.new(), 0.3)
				S.pose(model, "WingR", CFrame.new(), 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 3.2,
				fn = function(me, t)
					return rain(me, t, rec)
				end,
			}
		end,
	}
end
