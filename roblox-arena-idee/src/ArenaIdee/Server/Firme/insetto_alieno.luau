-- INSETTO ALIENO (stella L, summon): lo sciame di insettini alieni zampetta e pizzica come sempre. Ogni
-- tanto uno si ferma e dalla testa gli saltano fuori due OCCHIONI A MOLLA ("OOOH?") con le pupille che
-- ballano. Le molle si allungano fino sopra il nemico, che si ritrova due occhi enormi che lo fissano
-- dall'alto ("CHE GUARDI?", cerchio d'avviso)... e poi gli cascano in testa: "BOING-BONK!". Le molle si
-- riavvolgono di colpo e l'insetto resta tutto stordito: "@_@".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(15, 15, 20)
	local LIME = Color3.fromRGB(160, 255, 80)

	local function stick(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.1 or not p.Parent then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function eyes(me, t, rec)
		local model = me.model
		if rec.eyeBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[2] or LIME
		local c = G.fxColor(item.fx, cS)
		rec.eyeBusy = true
		S.hold(me, 2.2)
		local T = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, T)
		local h = math.clamp(me.height or 2, 1, 4)
		local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
		local set = {}
		for i = 1, 2 do
			set[i] = {
				ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = WHITE, life = 2.2 }),
				pupil = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = BLACK, life = 2.2 }),
				spring = S.part({ size = Vector3.new(0.2, 0.2, 1), color = cS, neon = true, life = 2.2 }),
				s = (i == 1) and -1 or 1,
			}
		end
		local st = { a = 0, y = 1.5, drop = 0 }
		S.loop(function(dt, tt)
			if not (set[1].ball.Parent and me.alive) then
				return false
			end
			local head = me.pos + UP * h
			for i = 1, 2 do
				local e = set[i]
				local home = head + side * e.s * 0.8 + UP * st.y
				local far = T + side * e.s * 1 + UP * (6 - st.drop)
				local p = home:Lerp(far, st.a) + Vector3.new(math.sin(tt * 30 + i), math.cos(tt * 27), 0) * 0.08
				e.ball.CFrame = CFrame.new(p)
				local look = (st.a > 0.5) and (T - p) or (G.pos(t) - p)
				if look.Magnitude < 0.1 then
					look = me.facing
				end
				local jig = Vector3.new(math.sin(tt * 17 + i * 2), math.cos(tt * 13 + i), 0) * 0.12
				e.pupil.CFrame = CFrame.new(p + look.Unit * 0.55 + jig)
				stick(e.spring, head + side * e.s * 0.3, p, 0.2 + 0.1 * math.sin(tt * 40))
			end
			return true
		end, 2.2)
		S.say(model, "OOOH?", cS, 0.6)
		S.anim(0.25, function(a)
			st.y = 1.5 * S.ease.back(a) + 0.2
		end)
		S.seq({
			{ 0.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.warn(T, 3.6, 0.8, c)
				S.anim(0.45, function(a)
					st.a = S.ease.out(a)
				end, function()
					S.say(T + UP * 8, "CHE GUARDI?", WHITE, 0.6)
				end)
			end },
			{ 1.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.12, function(a)
					st.drop = 4.5 * a * a
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", T + UP * 5, { tx = "BOING-BONK!", c = cS, size = 1.2 })
					S.fx("pop", { c = WHITE, pos = T + UP * 2, r = 3 })
					S.hit(me, T, 3.6, 6 * k, { knock = 8, stun = 0.7, fx = item.fx, bag = rec })
				end)
			end },
			{ 1.5, function()
				S.anim(0.25, function(a)
					st.a = 1 - a
					st.drop = 4.5 * (1 - a)
				end, function()
					if me.alive and model.Parent then
						S.show("label", model, { tx = "@_@", c = WHITE, size = 0.7 })
					end
				end)
			end },
			{ 2.2, function()
				rec.eyeBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.eyeN = (rec.eyeN or 0) + 1
			u.special = { every = 6, range = 20, pause = 2, next = G.now() + 0.4 + (rec.eyeN - 1) * 0.15, fn = function(me, t)
				return eyes(me, t, rec)
			end }
		end,
	}
end
