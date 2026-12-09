-- OBIETTIVO SBLOCCATO (stella M, aura): l'onda di gloria attorno a te resta. In piu' sopra il nemico appare
-- una LISTA DI SFIDE con tre caselle vuote: "SALTA", "GIRA", "VOLA". Una alla volta un enorme segno di
-- spunta cala dal cielo sul nemico (il cerchio e' l'avviso) e gliela fa completare per forza: un saltello,
-- una giravolta che lo confonde, e poi un volo vero. "3/3: OBIETTIVO SBLOCCATO!" e piovono coriandoli d'oro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local GREEN = Color3.fromRGB(80, 230, 110)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local TASKS = {
		{ tx = "SALTA", dmg = 5, up = 12 },
		{ tx = "GIRA", dmg = 5, up = 0, confuse = 1.2 },
		{ tx = "VOLA", dmg = 9, up = 32 },
	}

	local function list(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cG)
		local L = 3.3
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local boxes = {}
		for i = 1, 3 do
			local at = P + UP * 9 + side * ((i - 2) * 3.2)
			boxes[i] = S.part({ size = Vector3.new(2.2, 2.2, 0.3), color = WHITE, transp = 0.35, cf = CFrame.lookAt(at, at - d), life = L })
			S.say(at + UP * 1.8, TASKS[i].tx, WHITE, 0.9)
		end
		S.show("label", P + UP * 13, { tx = "SFIDE: 0/3", c = cG, size = 0.9 })
		local short = S.part({ size = Vector3.new(0.6, 1.6, 0.6), color = GREEN, neon = true, transp = 1, life = L })
		local long = S.part({ size = Vector3.new(0.6, 3.2, 0.6), color = GREEN, neon = true, transp = 1, life = L })
		local function check(pos, sc)
			local cf = CFrame.lookAt(pos, pos - d)
			short.Size = Vector3.new(0.6, 1.6, 0.6) * sc
			long.Size = Vector3.new(0.6, 3.2, 0.6) * sc
			short.CFrame = cf * CFrame.new(-0.6 * sc, -0.2 * sc, 0) * CFrame.Angles(0, 0, math.rad(45))
			long.CFrame = cf * CFrame.new(0.7 * sc, 0.5 * sc, 0) * CFrame.Angles(0, 0, math.rad(-30))
		end
		for i = 1, 3 do
			local tk = TASKS[i]
			local t0 = 0.15 + (i - 1) * 0.7
			S.seq({
				{ t0, function()
					if not u.alive then
						return
					end
					S.warn(P, 4, 0.6, c)
					short.Transparency = 0
					long.Transparency = 0
					S.anim(0.6, function(a)
						if short.Parent then
							check(P + UP * (14 - 11.5 * a * a), 1.6)
						end
					end)
				end },
				{ t0 + 0.6, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = tk.tx .. "!", c = GREEN, size = 1 })
					S.shake(P, 0.3)
					local _, hit = S.hit(u, P, 4, tk.dmg * k, { knock = 8, up = tk.up, fx = item.fx, bag = bag })
					if tk.confuse then
						for j = 1, #hit do
							S.status(hit[j].u, "confuse", tk.confuse, 1, u)
						end
					end
					boxes[i].Color = GREEN
					boxes[i].Material = Enum.Material.Neon
					boxes[i].Transparency = 0
					S.show("sparkle", boxes[i], { c = GREEN, n = 5 })
					short.Transparency = 1
					long.Transparency = 1
				end },
			})
		end
		S.seq({
			{ 2.35, function()
				S.show("label", P + UP * 13, { tx = "3/3: OBIETTIVO SBLOCCATO!", c = cG, size = 1.2 })
				S.show("confetti", P + UP * 8, { c = cG, c2 = WHITE, n = 24 })
				S.show("holo", P + UP * 9, { tx = "DING!", c = cG })
			end },
			{ 2.9, function()
				for i = 1, 3 do
					S.fade(boxes[i], 0.3)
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
			G.after(0.15, function()
				list(ps, item)
			end, "obiettivo_sbloccato")
		end,
	}
end
