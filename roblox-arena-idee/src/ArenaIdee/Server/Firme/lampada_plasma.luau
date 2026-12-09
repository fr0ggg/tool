-- LAMPADA AL PLASMA (stella L, beam): i fulmini viola escono dalla sfera come sempre. In piu' accanto a te
-- si posa una grande lampada al plasma con i filamenti che danzano nel vetro. Lancia tre TUBI AL NEON che si
-- piantano dritti attorno al nemico e... si accendono da soli, senza fili! "BZZ... BZZ... BZZ!" (il cerchio
-- e' l'avviso). Dentro la sfera tutti i filamenti si girano verso di lui: "FZZZAP!", i tubi si scaricano
-- l'uno sull'altro e scoppiano in una pioggia di luce viola che lo stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(190, 90, 255)
	local PINK = Color3.fromRGB(255, 120, 230)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local GLASS = Color3.fromRGB(200, 200, 255)
	local NF = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PURPLE
			local c = G.fxColor(item.fx, item.colors[2] or PINK)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.2
				local base = S.ground(G.pos(u) + side * 3.5)
				local O = base + UP * 3.4
				S.part({ shape = "Cylinder", size = Vector3.new(1.6, 2.2, 2.2), color = BLACK, life = L, cf = CFrame.new(base + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2) })
				local glass = S.part({ shape = "Ball", size = Vector3.new(3.6, 3.6, 3.6), color = GLASS, transp = 0.75, life = L, cf = CFrame.new(O) })
				local core = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.new(1, 1, 1), neon = true, life = L, cf = CFrame.new(O) })
				local fil = {}
				for i = 1, NF do
					fil[i] = S.part({ size = Vector3.new(0.12, 0.12, 1.6), color = cP, neon = true, life = L })
				end
				local st = { focus = 0 }
				S.loop(function(dt, t)
					if not core.Parent then
						return false
					end
					local toP = (P + UP * 2 - O).Unit
					for i = 1, NF do
						local a = t * (1.5 + i * 0.3) + i * 1.3
						local wander = Vector3.new(math.cos(a), math.sin(a * 1.7 + i), math.sin(a)).Unit
						local dirF = (wander:Lerp(toP + wander * 0.15, st.focus)).Unit
						local tip = O + dirF * 1.65
						fil[i].CFrame = CFrame.lookAt((O + tip) / 2, tip)
					end
					glass.Transparency = 0.75 - 0.15 * st.focus
					return S.alive(rec)
				end, L)
				S.say(glass, "BZZ...", cP, 0.6)
				-- tre tubi al neon volano attorno al nemico
				local tubes = {}
				for i = 1, 3 do
					local a = (i - 1) * math.pi * 2 / 3 + 0.5
					local at = P + (d * math.cos(a) + side * math.sin(a)) * 4.5 + UP * 2
					local tb = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.6, 0.6), color = GLASS, transp = 0.4, life = L })
					tubes[i] = { p = tb, at = at }
					S.anim(0.45, function(x)
						if tb.Parent then
							local pos = O:Lerp(at, x) + UP * math.sin(x * math.pi) * 5
							tb.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2 * x) * CFrame.Angles(x * 9, 0, 0)
						end
					end, function()
						S.fx("thud", { pos = S.ground(at), r = 1.5 })
					end)
				end
				S.warn(P, 5, 1.35, c)
				for i = 1, 3 do
					G.after(0.55 + i * 0.22, function()
						local tb = tubes[i].p
						if tb.Parent then
							tb.Material = Enum.Material.Neon
							tb.Color = cP
							tb.Transparency = 0
							S.say(tb, (i == 3) and "BZZ!" or "BZZ...", c, 0.4)
							S.show("sparkle", tb, { c = c, n = 5 })
						end
					end, "lampada_plasma tubo")
				end
				S.anim(1.2, function(a)
					st.focus = a
				end)
				S.seq({
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, 3 do
							S.fx("bolt", { c = c, from = tubes[i].at, to = tubes[(i % 3) + 1].at })
						end
						S.fx("bolt", { c = cP, from = O, to = tubes[1].at })
						S.show("label", P + UP * 7, { tx = "FZZZAP!", c = c, size = 1.4 })
						S.show("flash", P, { c = cP, r = 10 })
						S.hit(u, P, 5, 12 * k, { knock = 12, up = 6, stun = 0.7, fx = item.fx, bag = rec })
					end },
					{ 1.5, function()
						for i = 1, 3 do
							S.fx("pop", { c = cP, pos = tubes[i].at, r = 2 })
							S.fade(tubes[i].p, 0.2)
						end
						S.show("glyphs", P + UP * 3, { tx = "*", c = cP, n = 10, mode = "burst" })
					end },
					{ 2.2, function()
						S.say(glass, "...bzz.", cP, 0.6)
						S.fade(glass, 0.5)
						S.fade(core, 0.5)
						for i = 1, NF do
							S.fade(fil[i], 0.4)
						end
					end },
				})
			end, "lampada_plasma")
		end,
	}
end
