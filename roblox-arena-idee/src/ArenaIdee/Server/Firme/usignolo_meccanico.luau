-- USIGNOLO MECCANICO (stella R, summon): l'uccellino d'oro a molla che canta note stordenti resta. Ogni tanto
-- pero' propone un DUETTO: la chiavetta sulla schiena gira, lui canta "TI-TI-TUU?" e aspetta che il nemico gli
-- risponda. Silenzio... "?". Allora sentenzia "STONATO!": sopra il nemico compare un BEMOLLE gigante, il
-- segno musicale nero col pancino tondo, che dondola (il cerchio e' l'avviso) e poi gli cade in testa:
-- "BEMOLLE!", rimbalza e si sbriciola in tante notine. L'usignolo fa l'inchino: "TLIN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local INK = Color3.fromRGB(30, 30, 40)

	local function duet(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cG)
		S.hold(me, 3.2)
		me.facing = G.flatDir(me.pos, G.pos(t))
		local key = S.part({ size = Vector3.new(0.2, 0.9, 0.9), color = cG, mat = "Metal", life = 1.2 })
		S.loop(function(dt, tt)
			if not (key.Parent and model.Parent) then
				return false
			end
			key.CFrame = S.cf(model) * CFrame.new(0, S.height(model) * 0.8, 0.6) * CFrame.Angles(0, 0, tt * 12)
			return tt < 1.1
		end, 1.2)
		S.say(model, "TI-TI-TUU?", cG, 0.7)
		S.show("glyphs", model, { tx = "♪♫", c = cG, n = 5, mode = "rise", dur = 0.8 })
		local P = S.ground(G.pos(t))
		local stem = S.part({ size = Vector3.new(0.6, 7, 0.6), color = INK, mat = "SmoothPlastic", life = 2.6 })
		local belly = S.part({ shape = "Ball", size = Vector3.new(3.2, 3.2, 1), color = INK, mat = "SmoothPlastic", life = 2.6 })
		local st = { y = 30, sway = 0, lock = false }
		S.loop(function(dt, tt)
			if not (stem.Parent and S.alive(rec)) then
				return false
			end
			st.sway = st.sway + (dt or 0.03) * 5
			if not st.lock and t.alive then
				P = S.ground(G.pos(t))
			end
			local cf = CFrame.new(P + UP * (st.y + 3.5)) * CFrame.Angles(0, 0, math.sin(st.sway) * 0.25)
			stem.CFrame = cf
			belly.CFrame = cf * CFrame.new(1.3, -2, 0)
			return tt < 2.6
		end, 2.6)
		S.seq({
			{ 0.45, function()
				if t.alive then
					S.say(t.model, "?", Color3.new(1, 1, 1), 0.5)
				end
			end },
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "STONATO!", cG, 0.7)
				S.anim(0.35, function(a)
					st.y = 30 - 20 * S.ease.out(a)
				end)
			end },
			{ 1.0, function()
				if t.alive then
					P = S.ground(G.pos(t))
				end
				st.lock = true
				warn('[ArenaIdee] DBGLOCK', G.now(), tostring(P))
				S.warn(P, 4, 0.65, c)
			end },
			{ 1.3, function()
				S.anim(0.3, function(a)
					st.y = 10 - 10 * a * a
				end)
			end },
			{ 1.6, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 8, { tx = "BEMOLLE!", c = cG, size = 1.3 })
				S.show("glyphs", P + UP * 3, { tx = "♪♫♩", c = c, n = 8, mode = "burst", dur = 0.9 })
				local nn = S.hit(me, P, 4, 10 * k, { knock = 8, stun = 0.9, fx = item.fx, bag = rec })
				warn('[ArenaIdee] DBGUSI', G.now(), nn, tostring(G.pos(t)), tostring(P), t.isFighter, t.name)
				S.anim(0.4, function(a)
					st.y = 3 * math.sin(a * math.pi)
				end)
			end },
			{ 2.0, function()
				S.fade(stem, 0.3)
				S.fade(belly, 0.3)
				if me.alive and model.Parent then
					S.say(model, "TLIN!", cG, 0.6)
					S.pose(model, "Head", CFrame.Angles(math.rad(-30), 0, 0), 0.2)
				end
			end },
			{ 2.4, function()
				if model.Parent then
					S.pose(model, "Head", CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 7, range = 32, pause = 3.2, next = G.now() + 0.4, fn = function(me, t)
				return duet(me, t, rec)
			end }
		end,
	}
end
