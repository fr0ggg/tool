-- VALZER (stella I, strike): la pista che fa girare tutti verso il centro resta. In piu' attorno al
-- nemico si disegna un anello dorato e arriva una DAMA DI LUCE con la gonna a campana, che gli balla
-- intorno a tempo: "UN... DUE... TRE!". Sul TRE la gonna si apre larghissima e lo spazza (il cerchio
-- dove si aprira' si accende prima). Al secondo giro, sull'ultimo TRE, la dama fa il CASQUE' al centro
-- della pista: un inchino rotante che lancia il nemico in aria, tutto stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 210, 90)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local BEAT = 0.5
	local W = math.pi * 2 / (BEAT * 3) -- un giro ogni tre battiti

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or WHITE
			local c2 = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, c2)
			local R = 5.5 * math.clamp(item.size or 1, 0.9, 1.4)
			local st = { P = nil, flare = 0, center = 0, ang = 0 }
			-- la dama: gonna (tre anelli), busto, testa
			local skirt = {}
			for i = 1, 3 do
				skirt[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1, 1), color = (i == 3) and c2 or c1, neon = i == 3, transp = 0.15, life = 3.8 })
			end
			local body = S.part({ size = Vector3.new(0.8, 1.6, 0.5), color = c1, neon = true, transp = 0.2, life = 3.8 })
			local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = WHITE, neon = true, life = 3.8 })
			local function at(t)
				return st.P + Vector3.new(math.cos(t * W), 0, math.sin(t * W)) * R * (1 - st.center)
			end
			local t0 = G.now()
			S.loop(function(dt, t)
				if not (head.Parent and st.P) then
					return head.Parent ~= nil and t < 3.7
				end
				local tt = G.now() - t0
				local B = at(tt)
				local bob = math.abs(math.sin(tt * math.pi / BEAT)) * 0.5
				local spin = tt * 8 + st.center * tt * 20
				for i = 1, 3 do
					local d = (1.2 + i * 0.7) * (1 + st.flare * (R * 2 / 3.3 - 1)) * ((i == 3) and 1 or 0.85)
					skirt[i].Size = Vector3.new(0.4, d, d)
					skirt[i].CFrame = CFrame.new(B + UP * (1.8 - i * 0.45 + bob)) * CFrame.Angles(0, spin, math.pi / 2)
				end
				body.CFrame = CFrame.new(B + UP * (2.9 + bob)) * CFrame.Angles(0, spin, st.center * 0.6)
				head.Position = B + UP * (4.1 + bob)
				return t < 3.7
			end, 3.8)
			local function flareTo(hold)
				S.anim(0.15, function(a)
					st.flare = a
				end, function()
					S.anim(hold, function(a)
						st.flare = 1 - a
					end)
				end)
			end
			S.seq({
				{ 0.2, function()
					local e = u.alive and S.enemy(u, 50)
					st.P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 12))
					t0 = G.now() - 0.2
					S.show("ring", st.P + UP * 0.3, { c = c2, r = R, n = 2 })
					S.say(st.P + UP * 6, "UN...", c2, 0.4)
					-- dove la gonna si aprira' sul primo TRE
					S.warn(at(1.5), R, 0.9, c)
				end },
				{ 1.0, function()
					if st.P then
						S.say(st.P + UP * 6, "DUE...", c2, 0.4)
					end
				end },
				{ 1.5, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					flareTo(0.35)
					S.show("label", at(1.5) + UP * 5, { tx = "TRE!", c = c, size = 1.1 })
					S.hit(u, at(1.5), R, 5 * k, { knock = 10, fx = item.fx, bag = rec })
				end },
				{ 2.2, function()
					if st.P and u.alive then
						S.say(st.P + UP * 6, "UN, DUE...", c2, 0.6)
						S.warn(st.P, R * 0.8, 0.8, c)
						S.anim(0.8, function(a)
							st.center = S.ease.inOut(a)
						end)
					end
				end },
				{ 3.0, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					flareTo(0.5)
					S.show("label", st.P + UP * 7, { tx = "CASQUE'!", c = c, size = 1.4 })
					S.show("sparkle", st.P + UP * 2, { c = c2, n = 12 })
					S.fx("nova", { c = c2, pos = st.P + UP, r = R, big = false })
					local _, list = S.hit(u, st.P, R * 0.8, 8 * k, { knock = 8, up = 30, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.5, 1, u)
					end
				end },
				{ 3.4, function()
					for i = 1, 3 do
						S.fade(skirt[i], 0.3)
					end
					S.fade(body, 0.3)
					S.fade(head, 0.3)
				end },
			})
		end,
	}
end
