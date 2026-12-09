-- RISOTTO (stella H, costruzione): il pentolone fumante compare davanti a te e cura chi gli sta vicino
-- ("UN MESTOLO PER TE!"). Dentro c'e' un mestolo di legno lunghissimo che gira da solo. Quando vede un nemico
-- si alza dritto e sotto di lui compare il cerchio crema (l'avviso), poi si abbatte "MANTECATO!": lo
-- sbatte in aria e lo lascia appiccicoso di riso. Lo fa due volte, poi torna a mescolare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(250, 235, 180)
	local WOOD = Color3.fromRGB(170, 120, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 7
			rec.expires = G.now() + 7
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local c = item.colors[1] or CREAM
			local base = S.ground(spot)
			local pot = S.model(item, { height = 3.2 * sz })
			S.place(pot, S.face(base, dir))
			S.remove(pot, 7)
			S.fx("spawn", { c = c, pos = base, r = 4 })
			local handle = S.part({ size = Vector3.new(0.45, 0.45, 4), color = WOOD, mat = "Wood", life = 7 })
			local bowl = S.part({ shape = "Ball", size = Vector3.new(1.8, 0.8, 1.8), color = WOOD, mat = "Wood", life = 7 })
			local pivot = base + UP * 2.6 * sz
			-- stato del mestolo: theta (0 = dritto, pi/2 = steso), dir, lunghezza
			local st = { th = 0.35, d = dir, len = 4, stir = true }
			local healT = 0
			S.loop(function(dt, t)
				if not (S.alive(rec) and handle.Parent) then
					S.remove(handle)
					S.remove(bowl)
					return false
				end
				if st.stir then
					st.d = Vector3.new(math.cos(t * 3), 0, math.sin(t * 3))
				end
				local v = UP * math.cos(st.th) + st.d * math.sin(st.th)
				local tip = pivot + v * st.len
				handle.Size = Vector3.new(0.45, 0.45, st.len)
				handle.CFrame = CFrame.lookAt(pivot + v * st.len / 2, tip)
				bowl.CFrame = CFrame.lookAt(tip, tip + v)
				-- la cura: ogni secondo, chi della squadra e' vicino mangia
				healT = healT + dt
				if healT >= 1 then
					healT = 0
					local al = G.allies(u.team, base, 9)
					for i = 1, #al do
						G.heal(al[i].u, 5, u)
					end
					if #al > 0 then
						S.fx("heal", { amt = 5, pos = base + UP * 3 })
					end
					S.show("smoke", base + UP * 3.5 * sz, { c = c, n = 2, r = 1 })
				end
				return true
			end, 7)
			S.say(pot, "UN MESTOLO PER TE!", c, 1)

			local function slam(at0)
				G.after(at0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = G.nearestEnemy(u.team, base, 32)
					if not e then
						return
					end
					local P = S.ground(G.pos(e))
					local d = G.flatDir(base, P)
					local dist = math.clamp((P - base).Magnitude, 4, 30)
					st.stir = false
					st.d = d
					S.warn(P, 4.5, 0.75, c)
					S.say(pot, "ASSAGGIA!", c, 0.7)
					-- si alza dritto e si allunga
					local th0 = st.th
					S.anim(0.6, function(a)
						st.th = th0 * (1 - a)
						st.len = 4 + (dist - 4) * a
					end)
					G.after(0.75, function()
						if not S.alive(rec) then
							return
						end
						local thEnd = math.pi / 2 + math.atan(2.6 * sz / dist)
						S.anim(0.12, function(a)
							st.th = thEnd * a
						end, function()
							if not u.alive then
								return
							end
							S.show("label", P + UP * 5, { tx = "MANTECATO!", c = c, size = 1.1 })
							S.fx("pop", { c = c, pos = P, r = 4.5 })
							S.hit(u, P, 4.5, 9 * k, { bag = rec, fx = item.fx, knock = 12, up = 16, slow = 1.5 })
							G.after(0.35, function()
								S.anim(0.4, function(a)
									st.th = thEnd + (0.35 - thEnd) * a
									st.len = dist + (4 - dist) * a
								end, function()
									st.stir = true
								end)
							end, "risotto torna")
						end)
					end, "risotto mestolata")
				end, "risotto")
			end
			slam(0.4)
			slam(2.6)
		end,
	}
end
