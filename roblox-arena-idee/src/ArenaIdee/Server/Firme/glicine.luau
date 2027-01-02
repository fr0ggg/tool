-- GLICINE (stella N, trap): i grappoli che avvolgono chi passa restano. In piu' sopra il nemico cala un
-- PERGOLATO di legno con cinque grappoli viola appesi, che scendono come i fili di una MARIONETTA
-- (cerchio lilla): "PRESO!", lui resta avvolto. Il pergolato lo fa ballare a scatti di qua e di la'
-- ("UN PASSO DI DANZA!"), poi tira su tutti i fili di colpo: "HOP!", vola in aria fra i petali.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(190, 145, 235)
	local WOOD = Color3.fromRGB(125, 85, 50)
	local VINE = Color3.fromRGB(70, 120, 55)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local cL = item.colors[1] or LILAC
			local cV = item.colors[2] or Color3.fromRGB(125, 70, 185)
			local c = G.fxColor(item.fx, cL)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + (dir or Vector3.new(0, 0, -1)) * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local R = 4.5 * sz
				local L = 3.6
				local beam = S.part({ size = Vector3.new(0.8, 0.8, 10), color = WOOD, mat = "Wood", life = L })
				local bars = {}
				for i = 1, 2 do
					bars[i] = S.part({ size = Vector3.new(0.6, 0.6, 4), color = WOOD, mat = "Wood", life = L })
				end
				local strings, big, small = {}, {}, {}
				for i = 1, 5 do
					strings[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = VINE, life = L })
					big[i] = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = (i % 2 == 0) and cV or cL, mat = "Grass", life = L })
					small[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cL, mat = "Grass", life = L })
				end
				local st = { y = 17, len = 1.5, wrap = 0, dance = 0 }
				S.loop(function(dt, t)
					if not beam.Parent then
						return false
					end
					local sway = math.sin(t * 9) * 1.6 * st.dance
					local bp = P + UP * (st.y + math.abs(math.sin(t * 9)) * st.dance) + side * sway
					beam.CFrame = CFrame.lookAt(bp, bp + side)
					for i = 1, 2 do
						local o = bp + side * ((i == 1) and -3.5 or 3.5) + UP * 0.7
						bars[i].CFrame = CFrame.lookAt(o, o + d)
					end
					for i = 1, 5 do
						local top = bp + side * ((i - 3) * 1.9) - UP * 0.4
						local free = top - UP * st.len + d * math.sin(t * 3 + i) * 0.6
						local held = P + UP * (1.5 + (i % 3) * 0.8) + side * ((i - 3) * 0.55) + side * sway * 0.4
						local bot = free:Lerp(held, st.wrap)
						local mid = (top + bot) / 2
						local len = math.max(0.3, (bot - top).Magnitude)
						strings[i].Size = Vector3.new(0.25, 0.25, len)
						strings[i].CFrame = CFrame.lookAt(mid, bot)
						big[i].CFrame = CFrame.new(bot)
						small[i].CFrame = CFrame.new(bot - UP * 0.9)
					end
					return S.alive(rec)
				end, L)
				S.say(u.model, "UN PO' DI GLICINE?", cL, 0.8)
				S.warn(P, R, 1.0, c)
				S.anim(0.5, function(a)
					st.y = 17 - 7 * S.ease.out(a)
				end)
				S.seq({
					{ 0.5, function()
						S.anim(0.5, function(a)
							st.len = 1.5 + 5 * a
							st.wrap = a * a
						end)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PRESO!", c = cV, size = 1.1 })
						local _, list = S.hit(u, P, R, 6 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.1, 1, u)
							S.status(list[i].u, "confuse", 1.2, 1, u)
						end
						S.say(beam, "UN PASSO DI DANZA!", cL, 1)
						S.warn(P, R, 1.1, c)
						S.show("glyphs", P + UP * 5, { tx = "~", c = cL, mode = "rise", n = 6 })
						st.dance = 1
					end },
					{ 2.1, function()
						st.dance = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.y = 10 + 5 * S.ease.out(a)
							st.wrap = 1 - a
							st.len = 6.5 - 4 * a
						end)
						S.show("label", P + UP * 7, { tx = "HOP!", c = c, size = 1.3 })
						S.show("confetti", P + UP * 4, { c = cL, c2 = Color3.fromRGB(255, 255, 255), n = 18 })
						S.hit(u, P, R, 8 * k, { knock = 6, up = 40, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.fade(beam, 0.5)
						for i = 1, 2 do
							S.fade(bars[i], 0.5)
						end
						for i = 1, 5 do
							S.fade(strings[i], 0.5)
							S.fade(big[i], 0.5)
							S.fade(small[i], 0.5)
						end
					end },
				})
			end, "glicine")
		end,
	}
end
