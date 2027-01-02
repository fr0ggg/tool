-- GRISSINO (stella H, arma): le stoccate croccanti normali restano. Al primo colpo e poi ogni quattro,
-- "SHANGAI!": sopra il nemico compare un fascio di grissini legato con un nastro. Il nastro si scioglie e
-- i grissini piovono sparpagliati come bastoncini dello shangai, ognuno col suo cerchietto d'avviso, e si
-- piantano storti per terra. Poi si spezzano tutti insieme: "CROC!" e una nuvola di briciole.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREAD = Color3.fromRGB(225, 180, 110)
	local CRUMB = Color3.fromRGB(240, 210, 150)
	local N = 7

	local function shangai(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cb = item.colors[1] or BREAD
		local c = G.fxColor(item.fx, cb)
		local P = S.ground(G.pos(e))
		local top = P + UP * 12
		local L = 5 * math.clamp(item.size or 1, 0.8, 1.5)
		S.say(u.model, "SHANGAI!", cb, 0.8)
		local sticks, spots = {}, {}
		for i = 1, N do
			local ang = i * 2.4
			local r = (i == 1) and 0 or (1.5 + (i % 3) * 1.6)
			spots[i] = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r)
			sticks[i] = S.part({ shape = "Cylinder", size = Vector3.new(L, 0.45, 0.45), color = cb, mat = "Sand", life = 2.6,
				cf = CFrame.new(top + Vector3.new((i - 4) * 0.3, 0, 0)) * CFrame.Angles(0, 0, math.rad(90)) })
		end
		local ribbon = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.6, 2.6), color = item.colors[2] or Color3.fromRGB(220, 50, 60), life = 0.6,
			cf = CFrame.new(top) * CFrame.Angles(0, 0, math.rad(90)) })
		S.seq({
			{ 0.3, function()
				S.fx("poof", { c = Color3.new(1, 1, 1), pos = top, r = 2 })
				S.remove(ribbon)
				-- ogni grissino cade storto sul suo punto (cerchietto d'avviso per tutta la caduta)
				for i = 1, N do
					local st = sticks[i]
					local tilt = CFrame.Angles(math.rad(25 + (i % 3) * 12), i * 0.9, 0)
					local from = st.Position
					local to = spots[i] + UP * L * 0.35
					local delay = (i - 1) * 0.07
					S.warn(spots[i], 1.8, 0.6 + delay, c)
					G.after(delay, function()
						S.anim(0.6, function(a)
							if st.Parent then
								st.CFrame = CFrame.new(from:Lerp(to, a * a)) * tilt * CFrame.Angles(0, 0, math.rad(90))
							end
						end, function()
							if u.alive then
								S.fx("pop", { c = CRUMB, pos = spots[i], r = 1.5 })
								S.hit(u, spots[i], 1.8, 2 * k, { knock = 4, fx = item.fx, bag = w })
							end
						end)
					end, "grissino")
				end
			end },
			{ 1.45, function()
				S.warn(P, 5, 0.6, c)
				S.say(P + UP * 6, "...", CRUMB, 0.6)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CROC!", c = cb, size = 1.2 })
				S.show("smoke", P, { c = CRUMB, r = 5 })
				S.hit(u, P, 5, 4 * k, { knock = 20, up = 10, fx = item.fx, bag = w })
				for i = 1, N do
					local st = sticks[i]
					if st.Parent then
						local half = S.part({ shape = "Cylinder", size = Vector3.new(L / 2, 0.45, 0.45), color = cb, mat = "Sand", life = 1,
							cf = st.CFrame * CFrame.new(L / 4, 0, 0) })
						S.fly(half, half.Position, S.ground(half.Position + Vector3.new(math.cos(i), 0, math.sin(i)) * 3) + UP * 0.3, 0.4, 2, nil, 1)
						st.Size = Vector3.new(L / 2, 0.45, 0.45)
						st.CFrame = st.CFrame * CFrame.new(-L / 4, 0, 0)
						S.fade(st, 0.5)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			shangai(ps, item, w)
		end,
	}
end
