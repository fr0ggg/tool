-- GIULLARE (stella J, strike): lo scherzo di corte che fa girare tutti resta. In piu' dal cielo scende un
-- enorme BERRETTO A SONAGLI a tre punte colorate (il cerchio sotto il nemico e' l'avviso) e gli si infila
-- in testa: "IL BUFFONE ADESSO SEI TU!". I tre sonagli suonano uno dopo l'altro, "DLIN!" "DLON!" "DLAN!",
-- e a ogni scampanellata lui fa una piroetta tutto confuso. All'ultimo le punte girano come un'elica,
-- lo sollevano in aria e il berretto vola via ridendo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(220, 40, 50), Color3.fromRGB(40, 170, 70), Color3.fromRGB(250, 200, 40) }
	local BELL = Color3.fromRGB(255, 215, 90)
	local WORDS = { "DLIN!", "DLON!", "DLAN!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or COLS[1], item.colors[2] or COLS[2], item.colors[3] or COLS[3] }
			local c = G.fxColor(item.fx, BELL)
			local L = 4.1
			local band = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 2.6, 2.6), color = cols[3], life = L })
			local tips, bells = {}, {}
			for i = 1, 3 do
				tips[i] = S.part({ size = Vector3.new(0.9, 3, 0.9), color = cols[i], mat = "Fabric", life = L })
				bells[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = BELL, mat = "Metal", life = L })
			end
			band.Transparency = 1
			local st = { pos = nil, spin = 0, ring = { 0, 0, 0 }, on = false }
			S.loop(function(dt, t)
				if not band.Parent then
					return false
				end
				if not st.pos then
					return true
				end
				if st.who and st.who.alive and st.stick then
					st.pos = G.pos(st.who) + UP * 2.4
				end
				local base = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
				band.CFrame = base * CFrame.Angles(0, 0, math.pi / 2)
				for i = 1, 3 do
					local wig = math.sin(t * 8 + i) * 0.15 + st.ring[i] * math.sin(t * 40) * 0.4
					local cf = base * CFrame.Angles(0, i * math.pi * 2 / 3, 0) * CFrame.new(0, 0.4, -0.8)
						* CFrame.Angles(-0.9 - wig, 0, 0) * CFrame.new(0, 1.5, 0)
					tips[i].CFrame = cf
					bells[i].CFrame = cf * CFrame.new(0, 1.7, 0)
				end
				return true
			end, L)
			local P
			S.seq({
				{ 0.2, function()
					local e = u.alive and S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 12))
					st.pos = P + UP * 15
					band.Transparency = 0
					S.warn(P, 3.5, 0.7, c)
					local p0 = st.pos
					S.anim(0.7, function(a)
						st.pos = p0:Lerp(P + UP * 2.4, a * a)
						st.spin = a * 6
					end)
				end },
				{ 0.9, function()
					if not (P and u.alive and S.alive(rec)) then
						return
					end
					local _, list = S.hit(u, P, 3.5, 5 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
					if list[1] then
						st.who = list[1].u
						st.stick = true
					end
					S.say(st.pos + UP * 3, "IL BUFFONE ADESSO SEI TU!", cols[1], 1.0)
					S.warn(S.ground(st.pos), 3, 0.65, c)
				end },
			})
			-- i tre sonagli
			for i = 1, 3 do
				S.seq({
					{ 1.0 + i * 0.55, function()
						if not (st.pos and u.alive and S.alive(rec)) then
							return
						end
						local T = S.ground(st.pos)
						st.ring[i] = 1
						S.show("label", st.pos + UP * 3, { tx = WORDS[i], c = cols[i], size = 0.8 + i * 0.1 })
						S.show("ring", T + UP * 2, { c = BELL, r = 3, n = 1 })
						local _, list = S.hit(u, T, 3, 2 * k, { knock = 0, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "confuse", 0.8, 1, u)
						end
						if i < 3 then
							S.warn(T, 3, 0.55, c)
						else
							S.warn(T, 4, 0.65, cols[2])
						end
					end },
				})
			end
			S.seq({
				{ 3.3, function()
					if not (st.pos and u.alive and S.alive(rec)) then
						return
					end
					local T = S.ground(st.pos)
					st.stick = false
					S.show("label", st.pos + UP * 4, { tx = "DLIN-DLON-DLAN!", c = BELL, size = 1.2 })
					S.show("confetti", st.pos, { c = cols[1], c2 = cols[2], n = 16 })
					S.hit(u, T, 4, 6 * k, { knock = 5, up = 30, fx = item.fx, bag = rec })
					local p0 = st.pos
					S.anim(0.7, function(a)
						st.spin = 6 + a * 25
						st.pos = p0 + UP * (10 * a)
					end, function()
						S.fade(band, 0.2)
						for i = 1, 3 do
							S.fade(tips[i], 0.2)
							S.fade(bells[i], 0.2)
						end
					end)
				end },
			})
		end,
	}
end
