-- BANCO DA FALEGNAME (stella S, build): il banco dove ti aggiusti e curi chi ti sta vicino resta. In piu'
-- dietro al nemico sale il PANNELLO FORATO del banco, con le sagome dipinte di ogni attrezzo: martello e
-- chiave sono al loro posto, ma una sagoma a forma di omino e' vuota: "OGNI COSA AL SUO POSTO!", "MANCA...
-- TU!". Il pannello lo risucchia sulla sua sagoma (il cerchio avvisa) e lo appende a un gancio, fermo come
-- un attrezzo. Poi il gancio scatta, "PLONG!", e lo rimanda indietro di volo: "RIORDINATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOARD = Color3.fromRGB(170, 120, 75)
	local PAINT = Color3.fromRGB(250, 250, 245)
	local STEEL = Color3.fromRGB(185, 190, 200)
	local HANDLE = Color3.fromRGB(210, 60, 45)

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
			local cB = item.colors[2] or BOARD
			local cP = PAINT
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local W = P + d * 3.2
				local L = 3.6
				local board = S.part({ size = Vector3.new(11, 9, 0.4), color = cB, mat = "WoodPlanks", life = L })
				-- sagome dipinte (spec: dimensioni, posizione sul pannello)
				local SPEC = {
					{ Vector3.new(1.2, 1.2, 0.05), Vector3.new(0, 6.3, 0), "Cylinder" },
					{ Vector3.new(2, 2.4, 0.05), Vector3.new(0, 4.4, 0) },
					{ Vector3.new(0.6, 2.2, 0.05), Vector3.new(-1.4, 4.4, 0) },
					{ Vector3.new(0.6, 2.2, 0.05), Vector3.new(1.4, 4.4, 0) },
					{ Vector3.new(1.8, 2.4, 0.05), Vector3.new(0, 2, 0) },
					{ Vector3.new(0.5, 3, 0.05), Vector3.new(-3.8, 5, 0) },
					{ Vector3.new(1.6, 0.6, 0.05), Vector3.new(-3.8, 6.4, 0) },
					{ Vector3.new(0.5, 3, 0.05), Vector3.new(3.8, 4.6, 0) },
				}
				local paint = {}
				for i = 1, #SPEC do
					local sz = SPEC[i][1]
					if SPEC[i][3] then
						sz = Vector3.new(0.05, 1.2, 1.2)
					end
					paint[i] = S.part({ shape = SPEC[i][3], size = sz, color = cP, transp = 0.2, life = L })
				end
				local hamH = S.part({ size = Vector3.new(0.35, 2.8, 0.35), color = HANDLE, life = L })
				local hamT = S.part({ size = Vector3.new(1.4, 0.5, 0.5), color = STEEL, mat = "Metal", life = L })
				local wrench = S.part({ size = Vector3.new(0.4, 2.8, 0.3), color = STEEL, mat = "Metal", life = L })
				local hook = S.part({ size = Vector3.new(0.3, 0.3, 1.6), color = STEEL, mat = "Metal", life = L })
				-- rise = sale da terra, kick = il gancio scatta in avanti
				local st = { rise = 0, kick = 0, blink = false }
				S.loop(function(dt, t)
					if not board.Parent then
						return false
					end
					local base = CFrame.lookAt(W, W - d) * CFrame.new(0, -9 + 9 * st.rise, 0)
					board.CFrame = base * CFrame.new(0, 4.5, 0)
					for i = 1, #SPEC do
						local cf = base * CFrame.new(SPEC[i][2]) * CFrame.new(0, 0, -0.23)
						if SPEC[i][3] then
							cf = cf * CFrame.Angles(0, math.pi / 2, 0)
						end
						paint[i].CFrame = cf
						if i <= 5 then
							paint[i].Color = (st.blink and math.floor(t * 8) % 2 == 0) and c or cP
						end
					end
					hamH.CFrame = base * CFrame.new(-3.8, 5, -0.45)
					hamT.CFrame = base * CFrame.new(-3.8, 6.4, -0.45)
					wrench.CFrame = base * CFrame.new(3.8, 4.6, -0.45)
					hook.CFrame = base * CFrame.new(0, 7.3, -0.9 - 1.6 * st.kick)
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.rise = S.ease.back(a)
				end, function()
					S.fx("thud", { pos = W, r = 4 })
					S.say(W + UP * 10, "OGNI COSA AL SUO POSTO!", cP, 0.9)
				end)
				S.seq({
					{ 0.5, function()
						st.blink = true
						S.say(W + UP * 9, "MANCA... TU!", c, 0.8)
						S.warn(P, 4, 0.75, c)
					end },
					{ 1.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.blink = false
						S.show("label", W + UP * 6, { tx = "SLURP!", c = cB, size = 1 })
						local n, list = S.hit(u, P - d * 2, 4.5, 5 * k, { knock = 26, fx = item.fx, bag = rec })
						if list then
							for i = 1, #list do
								S.status(list[i].u, "stun", 1.0)
							end
						end
						S.show("ring", W + UP * 4 - d * 0.5, { c = cP, r = 3 })
					end },
					{ 1.8, function()
						S.say(W + UP * 9, "APPESO!", cP, 0.6)
						S.warn(P, 4.5, 0.65, c)
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.1, function(a)
							st.kick = a
						end, function()
							S.anim(0.3, function(a)
								st.kick = 1 - a
							end)
						end)
						S.show("label", W + UP * 7, { tx = "PLONG!", c = c, size = 1.3 })
						S.shake(P, 0.3)
						S.hit(u, W + d * 1.5, 6, 9 * k, { knock = 40, up = 16, fx = item.fx, bag = rec })
						S.say(W + UP * 10, "RIORDINATO!", cP, 0.7)
					end },
					{ 2.9, function()
						S.anim(0.5, function(a)
							st.rise = 1 - S.ease.inOut(a)
						end)
					end },
				})
			end, "banco_falegname")
		end,
	}
end
