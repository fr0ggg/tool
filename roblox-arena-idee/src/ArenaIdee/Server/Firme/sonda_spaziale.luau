-- SONDA SPAZIALE (stella L, summon): la sonda curiosa ti segue e spara laser come sempre. Ogni tanto si
-- ferma: "RACCOLTA CAMPIONE...". Allunga un braccino snodato con una paletta e sotto il nemico si accende
-- il cerchio: la paletta scava e solleva una zolla di terreno CON il nemico sopra ("CAMPIONE N.7!").
-- Un ologramma lo analizza... "RISULTATO: NOIOSO." e la sonda lo rimette giu' sbattendolo per terra: TUMP!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(230, 190, 60)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local DIRT = Color3.fromRGB(120, 90, 60)
	local HOLO = Color3.fromRGB(110, 255, 200)

	local function stick(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.1 or not p.Parent then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function sample(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, HOLO)
		local cG = item.colors[1] or GOLD
		local cS = item.colors[2] or SILVER
		S.hold(me, 2.8)
		local T = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, T)
		S.say(model, "RACCOLTA CAMPIONE...", cG, 0.8)
		S.warn(T, 4, 0.8, c)
		local seg1 = S.part({ size = Vector3.new(0.4, 0.4, 1), color = cS, mat = "Metal", life = 2.8 })
		local seg2 = S.part({ size = Vector3.new(0.35, 0.35, 1), color = cS, mat = "Metal", life = 2.8 })
		local elbow = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cG, mat = "Metal", life = 2.8 })
		local scoop = S.part({ size = Vector3.new(2.4, 0.3, 2), color = cG, mat = "Metal", life = 2.8 })
		local st = { tip = nil, r = 0, chunk = nil }
		local function base()
			return S.cf(model).Position
		end
		st.tip = base()
		S.loop(function(dt, tt)
			if not (scoop.Parent and me.alive and model.Parent) then
				return false
			end
			local A = base()
			local B = st.tip
			local E = (A + B) / 2 + UP * (2 + 3 * st.r)
			stick(seg1, A, E, 0.4)
			stick(seg2, E, B, 0.35)
			elbow.CFrame = CFrame.new(E)
			scoop.CFrame = S.face(B, me.facing) * CFrame.Angles(math.sin(tt * 3) * 0.1, 0, 0)
			if st.chunk and st.chunk.Parent then
				st.chunk.CFrame = CFrame.new(B + UP * 0.9)
			end
			return true
		end, 2.8)
		local A0 = base()
		S.anim(0.6, function(a)
			st.r = a
			st.tip = A0:Lerp(T + UP * 0.3, S.ease.out(a))
		end)
		S.seq({
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				st.chunk = S.part({ size = Vector3.new(3.6, 1.6, 3.6), color = DIRT, mat = "Ground", life = 1.9 })
				S.fx("uproot", { pos = T, r = 3 })
				S.show("label", T + UP * 5, { tx = "CAMPIONE N.7!", c = cG, size = 1 })
				S.hit(me, T, 4, 6 * k, { knock = 2, up = 30, fx = item.fx, bag = rec })
				S.anim(0.4, function(a)
					st.tip = (T + UP * 0.3):Lerp(T + UP * 8, S.ease.out(a))
				end)
			end },
			{ 1.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("holo", T + UP * 10, { tx = "ANALISI...", c = c, dur = 0.7 })
				S.show("glyphs", T + UP * 8, { tx = "01?", c = c, n = 8 })
				S.warn(T, 4.5, 0.8, c)
			end },
			{ 1.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(T + UP * 11, "RISULTATO: NOIOSO.", cS, 0.8)
				S.anim(0.25, function(a)
					st.tip = (T + UP * 8):Lerp(T + UP * 1, a * a)
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					if st.chunk then
						S.remove(st.chunk)
						st.chunk = nil
					end
					S.show("label", T + UP * 6, { tx = "TUMP!", c = cG, size = 1.3 })
					S.fx("thud", { pos = T, r = 4.5 })
					S.show("props", T + UP, { mode = "cube", c = DIRT, n = 8, size = 0.6 })
					S.hit(me, T, 4.5, 7 * k, { knock = 18, stun = 0.4, fx = item.fx, bag = rec })
				end)
			end },
			{ 2.3, function()
				S.anim(0.4, function(a)
					st.r = 1 - a
					st.tip = (T + UP * 1):Lerp(base(), a)
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 30, pause = 2.6, next = G.now() + 0.6, fn = function(me, t)
				return sample(me, t, rec)
			end }
		end,
	}
end
