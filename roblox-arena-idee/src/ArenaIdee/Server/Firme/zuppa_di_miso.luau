-- ZUPPA DI MISO (stella S, buff): la zuppa che ti rimette in sesto un sorso alla volta resta. In piu' sotto
-- il nemico si allarga una SCODELLA gigante di zuppa tiepida ("TIEPIDA, NON SCOTTA!") con tre cubetti di
-- tofu che galleggiano in giro. Dal fondo salgono pigre le nuvolette di miso, una, due, tre (il cerchio e'
-- l'avviso), finche' l'ultima, enorme e morbida, lo solleva: "FLUUUF!". Poi i cubetti di tofu saltano fuori
-- a turno e gli rimbalzano addosso, "TOF! TOF! TOF!", e lo lasciano lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOWL = Color3.fromRGB(130, 50, 40)
	local BROTH = Color3.fromRGB(215, 175, 110)
	local MISO = Color3.fromRGB(235, 210, 160)
	local TOFU = Color3.fromRGB(250, 248, 235)
	local R = 5

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BROTH
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(120, 180, 80))
		local P = S.ground(G.pos(e))
		local L = 3.4
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		local bowl = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1, 1), color = BOWL, life = L, cf = CFrame.new(P + UP * 0.5) * flat })
		local broth = S.part({ shape = "Cylinder", size = Vector3.new(1.25, 0.8, 0.8), color = cB, life = L, cf = CFrame.new(P + UP * 0.52) * flat })
		local tofu, clouds = {}, {}
		for i = 1, 3 do
			tofu[i] = S.part({ size = Vector3.new(1.3, 1.3, 1.3), color = TOFU, life = L })
			clouds[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = MISO, transp = 1, life = L })
		end
		-- tp[i] = posizione del tofu in volo (nil = galleggia nella scodella)
		local st = { tp = {} }
		S.loop(function(dt, t)
			if not bowl.Parent then
				return false
			end
			for i = 1, 3 do
				local a = t * 0.8 + i * math.pi * 2 / 3
				local p = st.tp[i] or (P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.4 + UP * (1.3 + math.sin(t * 3 + i) * 0.15))
				tofu[i].CFrame = CFrame.new(p) * CFrame.Angles(0, a, math.sin(t * 2 + i) * 0.2)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			local r = R * 2 * S.ease.back(a)
			bowl.Size = Vector3.new(1.2, r, r)
			broth.Size = Vector3.new(1.25, r - 0.9, r - 0.9)
		end)
		S.say(P + UP * 6, "TIEPIDA, NON SCOTTA!", cB, 0.9)
		S.warn(P, 3.5, 1.45, c)
		local function rise(i, at, big)
			S.seq({
				{ at, function()
					local cl = clouds[i]
					cl.Transparency = 0.35
					local off = big and Vector3.new() or Vector3.new(math.cos(i * 2), 0, math.sin(i * 2)) * 2
					S.anim(big and 0.4 or 0.7, function(a)
						local r = (big and 7 or 2.5) * S.ease.out(a)
						cl.Size = Vector3.new(r, r * 0.7, r)
						cl.CFrame = CFrame.new(P + off + UP * (0.8 + a * (big and 2 or 3)))
					end, function()
						S.fade(cl, 0.4)
					end)
					S.show("label", P + off + UP * 3, { tx = big and "FLUUUF!" or "BLOP", c = MISO, size = big and 1.3 or 0.6 })
				end },
			})
		end
		rise(1, 0.4, false)
		rise(2, 0.85, false)
		rise(3, 1.45, true)
		S.seq({
			{ 1.6, function()
				if u.alive then
					S.hit(u, P, 3.5, 7 * k, { knock = 4, up = 24, fx = item.fx, bag = bag })
				end
			end },
			{ 1.75, function()
				S.warn(P, 3.5, 0.75, TOFU)
				S.say(P + UP * 6, "TOF! TOF! TOF!", TOFU, 0.9)
			end },
		})
		for i = 1, 3 do
			local t0 = 1.95 + (i - 1) * 0.2
			S.seq({
				{ t0, function()
					local from = tofu[i].Position
					S.anim(0.45, function(a)
						st.tp[i] = from:Lerp(P + UP * 1.5, a) + UP * (6 * math.sin(a * math.pi))
					end, function()
						if u.alive then
							S.hit(u, P, 3.5, 2 * k, { knock = 5, slow = 1.5, fx = item.fx, bag = bag })
						end
						local p0 = st.tp[i]
						local out = Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 5
						S.anim(0.4, function(a)
							st.tp[i] = p0 + out * a + UP * (3 * math.sin(a * math.pi))
						end)
					end)
				end },
			})
		end
		S.seq({
			{ 2.9, function()
				S.fade(bowl, 0.35)
				S.fade(broth, 0.35)
				for i = 1, 3 do
					S.fade(tofu[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "zuppa_di_miso")
		end,
	}
end
