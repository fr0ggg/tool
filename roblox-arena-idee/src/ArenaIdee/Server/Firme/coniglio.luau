-- CONIGLIO (stella B): un coniglio si tuffa sotto terra; una gobba di terra corre a zig-zag verso il
-- nemico e sotto di lui il prato si crepa (avviso): il coniglio spunta e scalcia con le zampe di
-- dietro ("BOING!"). Poi salta altissimo, a terra compare la sua ombra e ricade a orecchie tese
-- come un martello ("TUNF!"). Dove atterra lascia una carota: chi della tua squadra la prende si cura.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(125, 90, 55)
	local CARROT = Color3.fromRGB(255, 130, 30)
	local LEAF = Color3.fromRGB(80, 180, 60)

	-- carote che curano (un solo ciclo per idea)
	local function carrots(rec)
		if rec.carrotLoop then
			return
		end
		rec.carrotLoop = true
		local u = S.owner(rec)
		S.loop(function()
			local keep = {}
			for _, c in ipairs(rec.carrots or {}) do
				local taken = false
				if c.body.Parent and G.now() < c.dies and u then
					local list = G.allies(u.team, c.pos, 2.5)
					for i = 1, #list do
						local o = list[i].u
						if o.alive and not o.isBuild then
							G.heal(o, 8, o)
							S.fx("heal", { amt = 8, pos = G.pos(o) })
							S.say(c.pos + UP * 2, "GNAM!", CARROT, 0.6)
							taken = true
							break
						end
					end
				else
					taken = true
				end
				if taken then
					S.remove(c.body)
					S.remove(c.leaf)
				else
					keep[#keep + 1] = c
				end
			end
			rec.carrots = keep
			if #keep == 0 then
				rec.carrotLoop = nil
				return false
			end
			return true
		end, 12)
	end

	local function dropCarrot(rec, at)
		rec.carrotCount = (rec.carrotCount or 0) + 1
		if rec.carrotCount > 3 then
			return
		end
		local body = S.part({ size = Vector3.new(0.6, 1.4, 0.6), shape = "Wedge", color = CARROT, life = 9, cf = CFrame.new(at + UP * 0.7) * CFrame.Angles(math.pi, 0, 0) })
		local leaf = S.part({ size = Vector3.new(0.7, 0.5, 0.7), color = LEAF, life = 9, cf = CFrame.new(at + UP * 1.6) })
		S.fx("pop", { pos = at, r = 1.2, c = CARROT })
		rec.carrots = rec.carrots or {}
		rec.carrots[#rec.carrots + 1] = { body = body, leaf = leaf, pos = at, dies = G.now() + 8 }
		carrots(rec)
	end

	local function burrow(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		-- un coniglio alla volta
		local now = G.now()
		if rec.digNext and now < rec.digNext then
			-- riprova appena tocca a lui
			if me.special then
				me.special.next = rec.digNext + math.random() * 0.4
			end
			return false
		end
		rec.digNext = now + 1.6
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, DIRT)
		local h = math.clamp(me.height or 2, 1, 6)
		S.hold(me, 3.4)

		-- 1) si tuffa sotto terra
		S.say(model, "SCAVO!", DIRT, 0.6)
		S.fx("poof", { pos = me.pos, r = 1.6, c = DIRT })
		S.anim(0.3, function(a)
			if me.alive then
				me.hover = -h * 1.3 * a
			end
		end, function()
			if me.alive then
				me.untargetable = true
			end
		end)
		-- 2) la gobba di terra corre a zig-zag
		local from = me.pos
		local P = S.ground(G.pos(t))
		local dir = G.flatDir(from, P)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local mound = S.part({ size = Vector3.new(2, 1.2, 2), shape = "Ball", color = DIRT, mat = "Ground", life = 1.4 })
		S.anim(0.8, function(a)
			if mound.Parent then
				local p = S.ground(from:Lerp(P, a) + side * math.sin(a * math.pi * 4) * 1.5)
				mound.CFrame = CFrame.new(p)
				if me.alive then
					me.pos = p
				end
				if math.random() < 0.2 then
					S.fx("poof", { pos = p, r = 0.8, c = DIRT })
				end
			end
		end, function()
			S.remove(mound)
		end)
		S.seq({
			{ 0.55, function()
				if me.alive then
					S.warn(P, 3, 0.6, c)
					S.fx("spikes", { pos = P, r = 2, c = DIRT })
				end
			end },
			-- 3) spunta e scalcia
			{ 1.15, function()
				if not me.alive then
					return
				end
				me.untargetable = nil
				me.pos = P
				me.facing = dir
				S.fx("uproot", { pos = P, r = 2.5 })
				S.pose(model, "LegBL", CFrame.Angles(math.rad(70), 0, 0), 0.1)
				S.pose(model, "LegBR", CFrame.Angles(math.rad(70), 0, 0), 0.1)
				S.anim(0.2, function(a)
					if me.alive then
						me.hover = -h * 1.3 * (1 - a) + h * 0.6 * a
					end
				end)
				if S.alive(rec) then
					S.hit(me, P, 3, 4 * k, { knock = 45, fx = item.fx, bag = rec })
				end
				S.show("label", P + UP * 3, { tx = "BOING!", c = Color3.new(1, 1, 1) })
			end },
			-- 4) salto altissimo e martellata a orecchie tese
			{ 1.45, function()
				if not me.alive then
					return
				end
				S.pose(model, "LegBL", CFrame.new(), 0.15)
				S.pose(model, "LegBR", CFrame.new(), 0.15)
				local P2 = t.alive and S.ground(G.pos(t)) or P
				S.warn(P2, 4, 0.9, Color3.fromRGB(40, 40, 40))
				S.say(model, "IIIH!", Color3.new(1, 1, 1), 0.6)
				local h0 = me.hover or 0
				S.anim(0.5, function(a)
					if me.alive then
						me.hover = h0 + (18 - h0) * S.ease.out(a)
					end
				end)
				S.seq({
					{ 0.5, function()
						if not me.alive then
							return
						end
						local from2 = me.pos
						S.pose(model, "Head", CFrame.Angles(math.rad(50), 0, 0), 0.15)
						S.anim(0.4, function(a)
							if me.alive then
								me.pos = S.ground(from2:Lerp(P2, a))
								me.hover = 18 * (1 - a * a)
							end
						end, function()
							if not me.alive then
								return
							end
							me.hover = 0
							S.pose(model, "Head", CFrame.new(), 0.2)
							S.fx("quake", { pos = P2, r = 5 })
							if S.alive(rec) then
								S.hit(me, P2, 4, 6 * k, { knock = 30, fx = item.fx, bag = rec })
							end
							S.show("label", P2 + UP * 3, { tx = "TUNF!", c = DIRT })
							dropCarrot(rec, S.ground(P2 + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 6))
						end)
					end },
				})
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 22,
				pause = 3.2,
				fn = function(me, t)
					return burrow(me, t, rec)
				end,
			}
		end,
		onEnd = function(rec)
			for _, c in ipairs(rec.carrots or {}) do
				S.remove(c.body)
				S.remove(c.leaf)
			end
			rec.carrots = {}
		end,
	}
end
