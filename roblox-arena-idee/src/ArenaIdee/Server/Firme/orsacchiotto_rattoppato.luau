-- ORSACCHIOTTO RATTOPPATO (stella L, summon): i tre peluche pieni di toppe mordicchiano come sempre. Ogni
-- tanto uno grida "GIOCHIAMO A CAVALLINA!" e salta il nemico avanti e indietro, sfiorandogli la testa coi
-- piedini morbidi ("HOP!", il cerchio e' l'avviso). Al terzo salto gli atterra proprio in testa e si
-- accoccola come un cappello di pelo: "CAPPELLO MORBIDO!", due carezze "PAT! PAT!" che gli rubano un po'
-- di vita, poi una capriola all'indietro e "CIAO CIAO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(150, 100, 60)
	local PATCH = Color3.fromRGB(150, 40, 50)
	local THREAD = Color3.fromRGB(245, 230, 200)
	local PINK = Color3.fromRGB(255, 130, 170)

	local function leapfrog(me, t, rec)
		local model = me.model
		if me.cavallina or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BROWN
		local cP = item.colors[2] or PATCH
		local c = G.fxColor(item.fx, PINK)
		me.cavallina = true
		S.hold(me, 3.5)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h0 = me.hover or 0
		local A, B = S.ground(P + d * 4.5), S.ground(P - d * 4.5)
		-- la toppa sul pancino, con i punti di cucitura
		local patch = S.part({ size = Vector3.new(1.3, 1.3, 0.2), color = cP, life = 3.4 })
		local st1 = S.part({ size = Vector3.new(1.5, 0.12, 0.25), color = THREAD, life = 3.4 })
		local st2 = S.part({ size = Vector3.new(0.12, 1.5, 0.25), color = THREAD, life = 3.4 })
		S.loop(function()
			if not (patch.Parent and me.alive) then
				return false
			end
			local f = me.facing or d
			local cf = CFrame.lookAt(me.pos, me.pos + f) * CFrame.new(0, (me.hover or 0) + (me.height or 3) * 0.45, -(me.radius or 1) - 0.2)
			patch.CFrame = cf * CFrame.Angles(0, 0, 0.3)
			st1.CFrame = cf * CFrame.Angles(0, 0, 0.3 + 0.785)
			st2.CFrame = cf * CFrame.Angles(0, 0, 0.3 + 0.785)
			return true
		end, 3.4)
		local function jump(from, to, dur, top, land)
			S.anim(dur, function(a)
				if me.alive then
					me.pos = from:Lerp(to, a)
					me.hover = h0 + land * a + top * 4 * a * (1 - a)
				end
			end)
		end
		S.say(model, "GIOCHIAMO A CAVALLINA!", cB, 0.9)
		S.warn(P, 4, 1.55, c)
		local head = (t.height or 5) + 0.2
		S.seq({
			{ 0.55, function()
				jump(S.ground(me.pos), A, 0.5, 8, 0)
			end },
			{ 0.8, function()
				if me.alive and S.alive(rec) then
					S.show("label", P + UP * 7, { tx = "HOP!", c = cB, size = 0.9 })
					S.hit(me, P, 4, 3 * k, { knock = 4, up = 6, fx = item.fx, bag = rec })
				end
			end },
			{ 1.1, function()
				me.facing = -d
				jump(A, B, 0.5, 8, 0)
			end },
			{ 1.35, function()
				if me.alive and S.alive(rec) then
					S.show("label", P + UP * 7, { tx = "HOP!", c = cB, size = 1 })
					S.hit(me, P, 4, 3 * k, { knock = 4, up = 6, fx = item.fx, bag = rec })
					S.warn(P, 3.5, 0.75, c)
				end
			end },
			{ 1.65, function()
				me.facing = d
				jump(B, P, 0.45, 6, head)
			end },
			{ 2.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "CAPPELLO MORBIDO!", cB, 0.8)
				S.show("glyphs", P + UP * (head + 3), { tx = "♥", c = PINK, n = 6, mode = "rise" })
				local _, list = S.hit(me, P, 3.5, 4 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.1, 1, me)
				end
			end },
			{ 2.45, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				for n = 0, 1 do
					G.after(n * 0.35, function()
						if not (me.alive and S.alive(rec)) then
							return
						end
						S.show("label", P + UP * (head + 4), { tx = "PAT!", c = PINK, size = 0.8 })
						local _, list = S.hit(me, P, 3.5, 2.5 * k, { knock = 0, fx = item.fx, bag = rec })
						if list and #list > 0 then
							G.heal(me, 4 * k, me)
						end
					end, "orsacchiotto pat")
				end
			end },
			{ 3.05, function()
				if not me.alive then
					return
				end
				S.say(model, "CIAO CIAO!", cB, 0.7)
				local from = me.pos
				local to = S.ground(P - d * 5)
				local hh = me.hover or 0
				S.anim(0.4, function(a)
					if me.alive then
						me.pos = from:Lerp(to, a)
						me.hover = h0 + (hh - h0) * (1 - a) + 5 * 4 * a * (1 - a)
					end
				end, function()
					me.hover = h0
				end)
				S.fade(patch, 0.3)
				S.fade(st1, 0.3)
				S.fade(st2, 0.3)
			end },
			{ 3.5, function()
				me.cavallina = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 28, pause = 3.3, next = G.now() + 0.4, fn = function(me, t)
				return leapfrog(me, t, rec)
			end }
		end,
	}
end
