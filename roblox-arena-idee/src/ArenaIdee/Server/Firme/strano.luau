-- STRANO (stella T, summon): la cosa stranissima che ti svolazza attorno e sputa gelatina resta, come
-- sempre. Ogni tanto pero' fa la cosa piu' strana di tutte: "BLIP?", sotto il nemico versa una pozzanghera
-- viola (il cerchio e' l'avviso) e... "PIOVE ALL'INSU'?!": le gocce partono da terra verso il cielo e se lo
-- portano su. Poi la pozzanghera si alza in piedi come una porticina tonda, ne esce un pesciolino col
-- cappellino che saluta, "STRANO, EH?", e rientra chiudendosi la porta dietro. Nessuno ha capito niente.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLA = Color3.fromRGB(150, 70, 210)
	local LIME = Color3.fromRGB(150, 240, 90)
	local ORANGE = Color3.fromRGB(255, 150, 40)
	local BLACK = Color3.fromRGB(25, 25, 30)

	local function weird(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cV = item.colors[1] or VIOLA
		local cL = item.colors[2] or LIME
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		S.hold(me, 2.4)
		S.say(me.model, "BLIP?", cL, 0.6)
		local pud = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 7, 7), color = cV, transp = 0.15, life = L })
		local st = { th = 0, s = 0.1 }
		S.loop(function()
			if not pud.Parent then
				return false
			end
			local n = UP * math.cos(st.th) - d * math.sin(st.th)
			local pos = P + UP * (0.1 + 3.5 * math.sin(st.th))
			pud.Size = Vector3.new(0.2, 7 * st.s, 7 * st.s)
			pud.CFrame = CFrame.fromMatrix(pos, n, sd)
			return S.alive(rec)
		end, L)
		S.anim(0.3, function(a)
			st.s = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.warn(P, 3.8, 0.7, c)
		S.seq({
			{ 0.75, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.say(P + UP * 6, "PIOVE ALL'INSU'?!", cL, 0.8)
				for i = 1, 8 do
					local a = i * 2.4
					local r = 1 + (i % 3)
					local p0 = P + Vector3.new(math.cos(a) * r, 0.3, math.sin(a) * r)
					G.after(i * 0.04, function()
						local dr = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.8, 0.5), color = cL, neon = true, life = 0.8 })
						S.anim(0.6, function(b)
							dr.CFrame = CFrame.new(p0 + UP * 16 * b * b)
						end)
					end, "strano goccia")
				end
				S.hit(me, P, 3.8, 6 * k, { up = 38, knock = 2, fx = item.fx, bag = rec })
			end },
			{ 1.5, function()
				if not S.alive(rec) then
					return
				end
				S.anim(0.35, function(a)
					st.th = math.rad(90) * S.ease.back(a)
				end)
			end },
			{ 1.9, function()
				if not S.alive(rec) then
					return
				end
				local door = P + UP * 3.6
				local fish = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.1, 1.8), color = ORANGE, life = 1.2 })
				local tail = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1, 0.9), color = ORANGE, life = 1.2 })
				local hat = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.7, 0.7), color = BLACK, life = 1.2 })
				S.anim(1.1, function(a)
					local out = 2.2 * math.sin(math.pi * a)
					local fp = door - d * out + UP * 0.2 * math.sin(a * 20)
					fish.CFrame = CFrame.lookAt(fp, fp + sd)
					tail.CFrame = CFrame.lookAt(fp - sd * 1.2, fp - sd * 2) * CFrame.Angles(0, 0, math.sin(a * 30) * 0.4)
					hat.CFrame = CFrame.new(fp + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2)
				end)
				S.say(door + UP * 2.5, "STRANO, EH?", cL, 0.8)
			end },
			{ 2.75, function()
				S.fade(pud, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.4,
				fn = function(me, t)
					return weird(me, t, rec)
				end,
			}
		end,
	}
end
