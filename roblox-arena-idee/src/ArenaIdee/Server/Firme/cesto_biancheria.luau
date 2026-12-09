-- CESTO DELLA BIANCHERIA (stella N, build): il cesto rovesciato che intrappola tra i panni resta. In piu'
-- dietro al nemico spunta un secondo cesto e ne salta fuori il nemico di tutti: il LENZUOLO CON GLI ANGOLI.
-- Si apre sopra di lui e pianta i quattro angoli elastici per terra come su un materasso: "TESO!". Ma non
-- sta mai fermo: gli angoli si staccano uno alla volta, "TAC! TAC! TAC!", e il lenzuolo gli sbatacchia
-- addosso (il cerchio avvisa). Alla fine si appallottola di colpo su di lui, "IMPOSSIBILE DA PIEGARE!",
-- e torna nel cesto tutto stropicciato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WICKER = Color3.fromRGB(215, 185, 135)
	local ELASTIC = Color3.fromRGB(255, 190, 210)
	local W = 7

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
			local cB = item.colors[1] or WICKER
			local cS = item.colors[2] or Color3.new(1, 1, 1)
			local c = G.fxColor(item.fx, ELASTIC)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = P + d * 7
				local L = 3.6
				local basket = S.prop("container", "basket", { cB, cS }, 3)
				S.remove(basket, L)
				S.place(basket, S.face(B, -d))
				S.fx("poof", { c = cB, pos = B, r = 2 })
				-- il lenzuolo e i suoi quattro angoli elastici
				local sheet = S.part({ size = Vector3.new(1, 0.12, 1), color = cS, mat = "Fabric", life = L })
				local corners = {}
				local CO = { { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 } }
				for i = 1, 4 do
					local cx, cz = CO[i][1], CO[i][2]
					corners[i] = {
						band = S.part({ size = Vector3.new(0.2, 0.2, 1), color = ELASTIC, mat = "Fabric", transp = 1, life = L }),
						knob = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = ELASTIC, life = L, transp = 1 }),
						x = cx, z = cz,
						anchor = S.ground(P + side * cx * 5 + d * cz * 5),
						hooked = false,
					}
				end
				local st = { C = B + UP * 3, w = 1, tx = 0, tz = 0, on = true }
				S.loop(function(dt, t)
					if not (st.on and sheet.Parent) then
						return false
					end
					local frame = CFrame.lookAt(st.C, st.C + d) * CFrame.Angles(st.tx, 0, st.tz)
					sheet.Size = Vector3.new(st.w, 0.12, st.w)
					sheet.CFrame = frame
					for i = 1, 4 do
						local co = corners[i]
						local cp = (frame * CFrame.new(co.x * st.w / 2, 0, -co.z * st.w / 2)).Position
						if co.hooked then
							local len = (co.anchor - cp).Magnitude
							co.band.Size = Vector3.new(0.2, 0.2, math.max(0.1, len))
							co.band.CFrame = CFrame.lookAt((cp + co.anchor) / 2, co.anchor)
							co.knob.CFrame = CFrame.new(co.anchor + UP * 0.3)
						else
							co.band.CFrame = CFrame.new(cp)
							co.knob.CFrame = CFrame.new(cp)
						end
					end
					return S.alive(rec)
				end, L)
				S.say(B + UP * 5, "IL LENZUOLO CON GLI ANGOLI!", cB, 0.8)
				S.warn(P, 3.6, 0.75, c)
				-- vola fuori dal cesto e si apre sopra il nemico
				S.anim(0.4, function(a)
					st.C = (B + UP * 3):Lerp(P + UP * 4.5, a) + UP * (4 * 4 * a * (1 - a))
					st.w = 1 + (W - 1) * a
				end)
				local function tac(i, tx, tz)
					local co = corners[i]
					co.hooked = false
					co.band.Transparency = 1
					co.knob.Transparency = 1
					S.show("label", co.anchor + UP * 3, { tx = "TAC!", c = c, size = 0.9 })
					S.anim(0.2, function(a)
						st.tx = st.tx + (tx - st.tx) * a
						st.tz = st.tz + (tz - st.tz) * a
					end)
					if S.alive(rec) and u.alive then
						S.hit(u, P, 3.4, 2 * k, { knock = 4, fx = item.fx, bag = rec })
					end
				end
				S.seq({
					{ 0.55, function()
						-- gli angoli si piantano per terra e il lenzuolo cala teso
						for i = 1, 4 do
							corners[i].hooked = true
							corners[i].band.Transparency = 0
							corners[i].knob.Transparency = 0
						end
						S.anim(0.2, function(a)
							st.C = (P + UP * 4.5):Lerp(P + UP * 2.6, a)
						end)
					end },
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TESO!", c = cS, size = 1.1 })
						S.hit(u, P, 3.6, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
						S.warn(P, 3.4, 1.4, c)
					end },
					{ 1.35, function()
						tac(1, 0.25, 0.15)
					end },
					{ 1.65, function()
						tac(3, -0.2, 0.3)
					end },
					{ 1.95, function()
						tac(2, 0.3, -0.25)
					end },
					{ 2.2, function()
						corners[4].hooked = false
						corners[4].band.Transparency = 1
						corners[4].knob.Transparency = 1
						S.say(P + UP * 7, "IMPOSSIBILE DA PIEGARE!", cB, 0.8)
						S.warn(P, 3.8, 0.65, c)
					end },
					{ 2.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- si appallottola di colpo su di lui
						local w0, c0 = st.w, st.C
						S.anim(0.18, function(a)
							st.w = w0 + (2.2 - w0) * a
							st.C = c0:Lerp(P + UP * 1.8, a)
							st.tx = st.tx + 3 * a
						end)
						S.show("label", P + UP * 6, { tx = "CI RINUNCIO!", c = cS, size = 1.3 })
						S.fx("thud", { pos = P, r = 3.8 })
						S.hit(u, P, 3.8, 7 * k, { knock = 14, up = 12, stun = 0.3, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						local c0 = st.C
						S.anim(0.35, function(a)
							st.C = c0:Lerp(B + UP * 2.5, a) + UP * (5 * 4 * a * (1 - a))
						end, function()
							st.on = false
							S.remove(sheet)
							S.fx("poof", { c = cS, pos = B + UP * 2, r = 1.6 })
						end)
					end },
				})
			end, "cesto")
		end,
	}
end
