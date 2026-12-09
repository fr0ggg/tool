-- RASCHIETTO (stella Q, melee): le grattate che rimpiccioliscono restano. Al primo colpo e poi ogni
-- quarto il nemico si ritrova addosso TRE MANI DI VERNICE vecchia, una sopra l'altra come gusci colorati:
-- "CHE CROSTA!". Un raschietto gigante arriva e le gratta via una alla volta, "SCRAAP!" (prima di ogni
-- passata si accende il cerchio), e le scaglie volano via arricciate. Sotto l'ultima: "TUTTO PULITO!",
-- e il nemico ne esce piu' piccolo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(195, 200, 210)
	local BLUE = Color3.fromRGB(40, 90, 190)
	local PAINT = { Color3.fromRGB(235, 80, 70), Color3.fromRGB(90, 190, 90), Color3.fromRGB(250, 210, 60) }

	local function scrape(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.crostaT = G.now() + 2.9
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cS)
		local life = 2.8
		local shells = {}
		for i = 1, 3 do
			local col = PAINT[i]
			if i == 1 and item.colors[3] then
				col = item.colors[3]
			end
			shells[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.2, 0.2), color = col, transp = 0.45, life = life })
		end
		local blade = S.part({ size = Vector3.new(3.4, 0.15, 2), color = cS, mat = "Metal", life = life })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 0.8, 0.8), color = cB, life = life })
		-- left = gusci rimasti, size = crescita, scr = posizione della lama (0 in alto, 1 in basso)
		local st = { left = 3, size = 0, scr = 0, ang = 0 }
		local function center()
			if e.alive then
				return S.ground(G.pos(e))
			end
			return st.last
		end
		st.last = S.ground(G.pos(e))
		S.loop(function()
			if not blade.Parent then
				return false
			end
			local P = center() or st.last
			st.last = P
			for i = 1, 3 do
				local s = shells[i]
				if s.Parent and i <= st.left then
					local r = (2 + i * 0.5) * st.size
					s.Size = Vector3.new(6, r * 2, r * 2)
					s.CFrame = CFrame.new(P + UP * 3) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
			local dir = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
			local edge = P + dir * (2.2 + st.left * 0.5) + UP * (6.5 - st.scr * 6)
			blade.CFrame = CFrame.lookAt(edge + dir * 1, edge + dir * 3) * CFrame.Angles(0.5, 0, 0)
			grip.CFrame = CFrame.lookAt(edge + dir * 3.6 + UP * 1.2, edge + dir * 8 + UP * 3) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, life)
		S.say(u.model, "CHE CROSTA!", cB, 0.7)
		S.anim(0.3, function(a)
			st.size = S.ease.back(a)
		end)
		S.show("label", st.last + UP * 8, { tx = "TRE MANI DI VERNICE!", c = PAINT[3], size = 0.8 })
		local locks = {}
		for n = 1, 3 do
			local at = 0.75 + (n - 1) * 0.55
			S.seq({
				{ at - 0.6, function()
					if u.alive and e.alive then
						locks[n] = S.ground(G.pos(e))
						S.warn(locks[n], 4, 0.6, c)
					end
				end },
				{ at, function()
					if not (u.alive and blade.Parent and locks[n]) then
						return
					end
					local i = st.left
					st.ang = st.ang + 2.1
					S.anim(0.18, function(a)
						st.scr = a
					end, function()
						st.scr = 0
					end)
					local flake = shells[i]
					if flake and flake.Parent then
						st.left = i - 1
						local p0 = flake.Position
						local away = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
						S.fly(flake, p0, p0 + away * 7 + UP * 3, 0.5, 4, function()
							S.fade(flake, 0.2)
						end, 2)
					end
					local last = n == 3
					S.show("label", locks[n] + UP * (6 + n * 0.4), { tx = last and "TUTTO PULITO!" or "SCRAAP!", c = last and cS or PAINT[4 - n], size = last and 1.2 or 0.8 })
					local _, list = S.hit(u, locks[n], 4, (last and 5 or 3) * k, { knock = last and 14 or 2, stun = 0.3, slow = 1.2, fx = item.fx, bag = bag })
					for j = 1, #list do
						S.status(list[j].u, "shrink", last and 3 or 1.2, 1, u)
					end
				end },
			})
		end
		S.seq({ { 2.3, function()
			S.fade(blade, 0.4)
			S.fade(grip, 0.4)
			S.show("sparkle", st.last + UP * 3, { c = cS, c2 = cB, n = 8 })
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.crostaT or 0) then
				return
			end
			scrape(ps, item, w)
		end,
	}
end
