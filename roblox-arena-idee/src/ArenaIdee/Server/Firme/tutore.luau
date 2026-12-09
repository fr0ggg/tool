-- TUTORE PER PIANTE (stella Q, throw): il bastoncino lanciato come un giavellotto resta. In piu' un tutore
-- gigante vola e si pianta di fianco al nemico, "TUNK!". Uno spago verde lo lega a un picchetto e lo tira
-- giu' all'indietro, piegandolo come un arco: "TIRA... TIRA..." (il cerchio e' l'avviso). Poi lo spago si
-- spezza, "SNAP!", e il tutore scatta in avanti come una molla e spazza il nemico per aria. Alla fine
-- trema tutto avanti e indietro: "BOIOIOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CANE = Color3.fromRGB(215, 185, 120)
	local GREEN = Color3.fromRGB(70, 160, 70)
	local LEN = 9

	local function bar(p, a, b, w)
		local len = (b - a).Magnitude
		if len < 0.05 then
			return
		end
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cC = item.colors[1] or CANE
			local cG = item.colors[2] or GREEN
			local c = G.fxColor(item.fx, cG)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local C = P + side * 3.5
				local toP = -side
				local PEG = C + side * 5
				local L = 3.4
				local cane = S.part({ size = Vector3.new(0.5, 0.5, LEN), color = cC, mat = "Wood", life = L })
				local band = S.part({ size = Vector3.new(0.6, 0.6, 0.4), color = cG, cf = CFrame.new(C + UP * (LEN - 1)), life = L })
				local twine = S.part({ size = Vector3.new(0.12, 0.12, 1), color = cG, transp = 1, life = L })
				local peg = S.part({ size = Vector3.new(0.4, 1, 0.4), color = cC, mat = "Wood", transp = 1, life = L })
				peg.CFrame = CFrame.new(PEG + UP * 0.4)
				-- st.th = angolo del tutore (0 dritto, negativo = tirato indietro, positivo = verso il nemico)
				local st = { th = 0, flying = true, tied = false }
				local function tipOf(th, len)
					return C + (UP * math.cos(th) + toP * math.sin(th)) * len
				end
				S.loop(function()
					if not cane.Parent then
						return false
					end
					if not st.flying then
						local tip = tipOf(st.th, LEN)
						bar(cane, C - (tip - C).Unit * 0.6, tip, 0.5)
						band.CFrame = CFrame.lookAt(tipOf(st.th, LEN - 1), tip)
						if st.tied then
							bar(twine, tipOf(st.th, LEN - 1), PEG + UP * 0.8, 0.12)
						end
					end
					return S.alive(rec)
				end, L)
				-- il lancio: vola a giavellotto e si pianta
				local from = G.pos(u) + UP * 3
				local land = tipOf(0, LEN / 2)
				S.anim(0.45, function(a)
					local q = from:Lerp(land, a) + UP * (8 * a * (1 - a))
					local look = (land - from) + UP * (8 * (1 - 2 * a))
					cane.CFrame = CFrame.lookAt(q, q + look)
				end, function()
					st.flying = false
					S.show("label", C + UP * 3, { tx = "TUNK!", c = cC, size = 0.9 })
					S.fx("thud", { pos = C, r = 1.5 })
				end)
				S.seq({
					{ 0.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.tied = true
						twine.Transparency = 0
						peg.Transparency = 0
						S.say(PEG + UP * 4, "TIRA... TIRA...", cG, 0.9)
						S.warn(P, 3.6, 1.25, c)
						S.anim(0.9, function(a)
							st.th = -1.05 * S.ease.out(a) + math.sin(a * 30) * 0.02
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.tied = false
						twine.Transparency = 1
						S.show("label", PEG + UP * 3, { tx = "SNAP!", c = cG, size = 0.9 })
						S.anim(0.18, function(a)
							st.th = -1.05 + 2.45 * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "SWISH!", c = cC, size = 1.2 })
							S.show("props", P + UP * 1.5, { mode = "wedge", c = cG, n = 6, size = 0.35 })
							S.hit(u, P, 3.6, 10 * k, { up = 16, knock = 22, fx = item.fx, bag = rec })
						end)
					end },
					{ 1.85, function()
						S.say(C + UP * 10, "BOIOIOING!", cC, 0.8)
						S.anim(0.9, function(a)
							st.th = 1.4 * math.cos(a * 22) * (1 - a) * (1 - a)
						end)
					end },
					{ 2.9, function()
						for _, p in ipairs({ cane, band, twine, peg }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "tutore")
		end,
	}
end
