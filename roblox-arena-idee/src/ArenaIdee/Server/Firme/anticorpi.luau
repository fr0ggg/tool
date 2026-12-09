-- ANTICORPI (stella L, summon): i globuli bianchi danno la caccia come sempre. Ogni tanto uno fischia
-- "INTRUSO!" e lancia sopra il nemico una grossa etichetta gialla a forma di Y che lampeggia (il cerchio e'
-- l'avviso). Allora tutta la squadra spara i suoi anticorpini, tante piccole Y che volano ad arco e si
-- agganciano tutt'intorno a lui: "INTRUSO ETICHETTATO!". Poi scoppiano insieme in scintille: "ZONA PULITA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local YEL = Color3.fromRGB(255, 225, 90)

	-- una Y: gambo e due braccia
	local function makeY(sz, col, life)
		return {
			s = S.part({ size = Vector3.new(0.3, 1.1, 0.3) * sz, color = col, neon = true, life = life }),
			a = S.part({ size = Vector3.new(0.3, 0.9, 0.3) * sz, color = col, neon = true, life = life }),
			b = S.part({ size = Vector3.new(0.3, 0.9, 0.3) * sz, color = col, neon = true, life = life }),
			sz = sz,
		}
	end
	local function placeY(y, cf)
		local z = y.sz
		y.s.CFrame = cf * CFrame.new(0, -0.55 * z, 0)
		y.a.CFrame = cf * CFrame.Angles(0, 0, 0.6) * CFrame.new(0, 0.45 * z, 0)
		y.b.CFrame = cf * CFrame.Angles(0, 0, -0.6) * CFrame.new(0, 0.45 * z, 0)
	end
	local function fadeY(y, t)
		S.fade(y.s, t)
		S.fade(y.a, t)
		S.fade(y.b, t)
	end

	local function tag(me, t, rec)
		if rec.tBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.tBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(t))
		local R = 5
		local crew = {}
		for _, h in ipairs(rec.units or {}) do
			if h.alive and h.model and h.model.Parent then
				crew[#crew + 1] = h
				S.hold(h, 1.9)
			end
		end
		S.say(me.model, "INTRUSO!", c, 0.8)
		-- la grande etichetta a Y vola sopra il nemico e lampeggia
		local big = makeY(2.2, cY, 2.6)
		local from = G.pos(me) + UP * 2
		local top = P + UP * 7.5
		S.anim(0.35, function(a)
			if big.s.Parent then
				placeY(big, CFrame.new(from:Lerp(top, a) + UP * math.sin(a * math.pi) * 4) * CFrame.Angles(0, a * 6, 0))
			end
		end, function()
			if not S.alive(rec) then
				return
			end
			S.warn(P, R, 0.95, c)
			S.show("spot", P, { c = cY, r = R, dur = 0.9 })
			S.anim(1.6, function(a)
				if big.s.Parent then
					placeY(big, CFrame.new(top + UP * math.sin(a * 12) * 0.3) * CFrame.Angles(0, a * 8, 0))
					local on = math.floor(a * 12) % 2 == 0
					big.s.Transparency = on and 0 or 0.6
					big.a.Transparency = on and 0 or 0.6
					big.b.Transparency = on and 0 or 0.6
				end
			end)
		end)
		-- gli anticorpini: due per globulo, al massimo otto
		local minis = {}
		local nM = math.min(8, math.max(4, #crew * 2))
		for i = 1, nM do
			local src = crew[((i - 1) % math.max(1, #crew)) + 1] or me
			local a = (i / nM) * math.pi * 2
			minis[i] = { y = makeY(1, WHITE, 2.6), from = G.pos(src) + UP * 1.5, to = P + UP * 2.2 + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.8, ang = a }
		end
		for i = 1, nM do
			local m = minis[i]
			placeY(m.y, CFrame.new(m.from))
			G.after(0.45 + i * 0.05, function()
				if not S.alive(rec) then
					return
				end
				S.anim(0.6, function(a)
					if m.y.s.Parent then
						local p = m.from:Lerp(m.to, a) + UP * math.sin(a * math.pi) * 6
						-- arrivano con le braccia della Y verso il nemico
						local look = CFrame.lookAt(p, P + UP * 2.2)
						placeY(m.y, look * CFrame.Angles(-math.pi / 2 * a, 0, a * 4 * (1 - a)))
					end
				end)
			end, "anticorpi mini")
		end
		S.seq({
			{ 1.3, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 6, { tx = "INTRUSO ETICHETTATO!", c = c, size = 1.1 })
				S.hit(me, P, R, 7 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
				S.warn(P, R, 0.55, c)
			end },
			{ 1.85, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 8, { tx = "ZONA PULITA!", c = WHITE, size = 1.3 })
				S.show("sparkle", P + UP * 2, { c = WHITE, n = 14 })
				S.fx("pop", { c = cY, pos = P + UP * 2, r = 3 })
				S.hit(me, P, R, 6 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
				for i = 1, nM do
					fadeY(minis[i].y, 0.3)
				end
				fadeY(big, 0.3)
			end },
			{ 2.3, function()
				rec.tBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.tN = (rec.tN or 0) + 1
			if rec.tN ~= 1 then
				return
			end
			u.special = {
				every = 8,
				range = 32,
				pause = 2,
				next = G.now() + 0.6,
				fn = function(me, t)
					return tag(me, t, rec)
				end,
			}
		end,
	}
end
