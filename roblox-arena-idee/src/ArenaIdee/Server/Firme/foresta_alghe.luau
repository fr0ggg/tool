-- FORESTA DI ALGHE (stella P, trap): le alghe che avvolgono le gambe restano. In piu' attorno al nemico
-- spuntano sei alghe giganti che ondeggiano nella corrente, "FRUSC FRUSC..." (cerchio verde = avviso),
-- e si INTRECCIANO sopra la sua testa come un cestino: "PRESO NELLA TRECCIA!". Le alghe vere hanno le
-- palline piene d'aria per stare a galla: in cima se ne gonfiano tre, il cestino sale come un palloncino
-- col nemico dentro... finche' "PLOP! PLOP! PLOP!" le palline scoppiano e lui ricade giu' di botto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local KELP = Color3.fromRGB(70, 120, 50)
	local OLIVE = Color3.fromRGB(150, 150, 60)
	local N = 6

	local function seg(p, a, b)
		local m = (a + b) / 2
		local len = math.max(0.2, (b - a).Magnitude)
		p.Size = Vector3.new(0.7, len, 0.3)
		p.CFrame = CFrame.lookAt(m, b) * CFrame.Angles(-math.pi / 2, 0, 0)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cK = item.colors[1] or KELP
			local cO = item.colors[2] or OLIVE
			local c = G.fxColor(item.fx, cK)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.4
				local lo, hi, floats = {}, {}, {}
				for i = 1, N do
					lo[i] = S.part({ size = Vector3.new(0.7, 1, 0.3), color = cK, mat = "Grass", life = L })
					hi[i] = S.part({ size = Vector3.new(0.7, 1, 0.3), color = (i % 2 == 0) and cO or cK, mat = "Grass", life = L })
				end
				for i = 1, 3 do
					floats[i] = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = cO, mat = "SmoothPlastic", transp = 1, life = L })
				end
				local st = { grow = 0, braid = 0, lift = 0, float = 0, fall = 0, popped = 0 }
				S.loop(function(dt, t)
					if not lo[1].Parent then
						return false
					end
					local H = 9 * st.grow
					local top = P + UP * (H + st.lift)
					for i = 1, N do
						local a = i * math.pi * 2 / N
						local out = Vector3.new(math.cos(a), 0, math.sin(a))
						local sway = Vector3.new(math.sin(t * 2 + i), 0, math.cos(t * 1.7 + i)) * 0.8 * (1 - st.braid)
						local b = P + out * 3.4 + UP * st.lift * 0.6
						local mid = b + UP * (H * 0.5 + 0.2) + sway + out * st.fall * 2
						local tipOpen = b + UP * (H + 0.4) + sway * 2 + out * (1 + st.fall * 4)
						local tip = tipOpen:Lerp(top + out * 0.4, st.braid)
						seg(lo[i], b, mid)
						seg(hi[i], mid, tip)
					end
					for i = 1, 3 do
						local f = floats[i]
						if f.Parent and i <= st.popped then
							f.Transparency = 1
						elseif f.Parent then
							local a = i * math.pi * 2 / 3 + t
							local s = 0.2 + 2 * st.float
							f.Size = Vector3.new(s, s, s)
							f.Transparency = (st.float > 0.05) and 0.1 or 1
							f.CFrame = CFrame.new(top + UP * (s * 0.5) + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.1)
						end
					end
					return true
				end, L)
				S.anim(0.5, function(a)
					st.grow = S.ease.back(a)
				end)
				S.say(P + UP * 10, "FRUSC FRUSC...", cK, 0.8)
				S.warn(P, 3.6, 0.9, c)
				S.seq({
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.braid = S.ease.out(a)
						end)
						S.show("label", P + UP * 11, { tx = "PRESO NELLA TRECCIA!", c = cK, size = 1 })
						local _, list = S.hit(u, P, 3.6, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "lift", 1.2)
						end
						S.anim(0.4, function(a)
							st.float = S.ease.back(a)
						end)
						S.anim(1, function(a)
							st.lift = 3.5 * S.ease.inOut(a)
						end)
					end },
					{ 1.5, function()
						S.warn(P, 4.5, 0.75, c)
					end },
					{ 1.9, function()
						st.popped = 1
						S.fx("pop", { c = cO, pos = P + UP * 12, r = 1.5 })
						S.show("label", P + UP * 13, { tx = "PLOP!", c = cO, size = 0.8 })
					end },
					{ 2.05, function()
						st.popped = 2
						S.fx("pop", { c = cO, pos = P + UP * 12, r = 1.5 })
						S.show("label", P + UP * 14, { tx = "PLOP!", c = cO, size = 0.9 })
					end },
					{ 2.25, function()
						st.popped = 3
						for i = 1, 3 do
							S.remove(floats[i])
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 15, { tx = "PLOP!", c = cO, size = 1.1 })
						S.anim(0.2, function(a)
							st.lift = 3.5 * (1 - a)
							st.braid = 1 - a
							st.fall = a
						end)
						S.fx("thud", { pos = P, r = 4 })
						S.show("props", P + UP, { mode = "wedge", c = cK, n = 8, size = 0.4 })
						S.hit(u, P, 4.5, 7 * k, { knock = 14, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						for i = 1, N do
							S.fade(lo[i], 0.5)
							S.fade(hi[i], 0.5)
						end
					end },
				})
			end, "foresta_alghe")
		end,
	}
end
