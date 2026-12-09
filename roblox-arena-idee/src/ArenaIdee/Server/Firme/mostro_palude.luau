-- MOSTRO DELLA PALUDE (stella L, summon): il blob di fango abbraccia e smelma come sempre. Ogni tanto
-- dalla sua testa spunta un ranocchio che salta in testa al nemico, "CRA!". Il blob, preoccupato
-- ("ASPETTAMI!"), si squaglia nella sua pozzanghera, che scivola per terra fino ai piedi del nemico
-- facendo "BLUB BLUB..." (il cerchio e' l'avviso). Poi "BLOP!": il blob rispunta dal fango proprio sotto
-- di lui come un tappo di sughero e lo sbalza in aria tutto melmoso. Il ranocchio torna a casa: "CRA CRA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(90, 100, 50)
	local FROG = Color3.fromRGB(110, 210, 80)
	local SLIME = Color3.fromRGB(150, 230, 60)

	local function bog(me, t, rec)
		local model = me.model
		if me.palude or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cM = item.colors[2] or MUD
		local c = G.fxColor(item.fx, item.colors[3] or SLIME)
		me.palude = true
		S.hold(me, 3.6)
		local P = S.ground(G.pos(t))
		local h0 = me.hover or 0
		local hh = (me.height or 5) + 1
		local L = 3.5
		local frog = S.part({ shape = "Ball", size = Vector3.new(1.3, 0.9, 1.3), color = FROG, life = L })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.new(1, 1, 1), life = L })
		end
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.1, 0.1), color = cM, transp = 0.15, life = L })
		local st = { frog = nil, pr = 0, pp = S.ground(me.pos) }
		local function frogAt()
			return st.frog or (me.pos + UP * ((me.hover or 0) + (me.height or 5) + 0.4))
		end
		S.loop(function(dt, tt)
			if not frog.Parent then
				return false
			end
			local f = frogAt()
			frog.CFrame = CFrame.new(f)
			eyes[1].CFrame = CFrame.new(f + Vector3.new(-0.35, 0.45, 0))
			eyes[2].CFrame = CFrame.new(f + Vector3.new(0.35, 0.45, 0))
			local r = st.pr * (1 + 0.06 * math.sin(tt * 12))
			puddle.Size = Vector3.new(0.2, math.max(0.1, r), math.max(0.1, r))
			puddle.CFrame = CFrame.new(st.pp + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		local function hop(to, dur, done)
			local from = frogAt()
			S.anim(dur, function(a)
				st.frog = from:Lerp(to, a) + UP * (4 * 4 * a * (1 - a))
			end, done)
		end
		local head = P + UP * ((t.height or 5) + 0.4)
		S.say(frog, "CRA!", FROG, 0.6)
		S.warn(P, 3, 0.6, c)
		hop(head, 0.55, function()
			if me.alive and S.alive(rec) then
				local _, list = S.hit(me, P, 3, 2 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2, 1, me)
				end
			end
		end)
		S.seq({
			{ 0.6, function()
				if not me.alive then
					return
				end
				S.say(model, "ASPETTAMI!", cM, 0.6)
				st.pp = S.ground(me.pos)
				S.anim(0.4, function(a)
					st.pr = 7 * a
					if me.alive then
						me.hover = h0 - hh * a
					end
				end)
			end },
			{ 1.0, function()
				local from = st.pp
				S.show("glyphs", from + UP * 2, { tx = "o", c = cM, n = 6, mode = "rise" })
				S.anim(0.6, function(a)
					st.pp = from:Lerp(P, a)
					if me.alive then
						me.pos = st.pp
					end
				end)
				S.say(P + UP * 5, "BLUB BLUB...", c, 0.7)
			end },
			{ 1.35, function()
				if S.alive(rec) then
					S.warn(P, 4.5, 0.75, c)
				end
			end },
			{ 2.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 8, { tx = "BLOP!", c = c, size = 1.4 })
				S.fx("geyser", { c = cM, pos = P, r = 4.5 })
				S.hit(me, P, 4.5, 7 * k, { knock = 10, up = 22, slow = 2, fx = item.fx, bag = rec })
				S.anim(0.5, function(a)
					if me.alive then
						me.hover = h0 - hh + (hh + 4) * math.sin(a * math.pi * 0.5) - 4 * a * a
					end
				end, function()
					me.hover = h0
				end)
			end },
			{ 2.7, function()
				if not me.alive then
					return
				end
				st.frog = frogAt()
				local home = me.pos + UP * ((me.hover or 0) + (me.height or 5) + 0.4)
				hop(home, 0.45, function()
					st.frog = nil
					S.say(frog, "CRA CRA!", FROG, 0.6)
				end)
				S.anim(0.5, function(a)
					st.pr = 7 * (1 - a)
				end)
			end },
			{ 3.3, function()
				S.fade(frog, 0.2)
				S.fade(eyes[1], 0.2)
				S.fade(eyes[2], 0.2)
				S.remove(puddle)
			end },
			{ 3.6, function()
				me.palude = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 8, range = 28, pause = 3.4, next = G.now() + 0.4, fn = function(me, t)
				return bog(me, t, rec)
			end }
		end,
	}
end
