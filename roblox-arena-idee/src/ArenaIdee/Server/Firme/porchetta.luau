-- PORCHETTA (stella R, summon): la porchetta croccante che carica a testa bassa resta. Ogni tanto si ferma,
-- "OINK! A ROTOLO!", e davanti a lei salta fuori un grosso ROTOLO di porchetta legato con lo spago. Il
-- rotolo parte lungo la striscia accesa e travolge il nemico, "ROTOLA!", poi gli si ferma davanti: gli spaghi
-- saltano uno alla volta, "TAC! TAC! TAC!", e il rotolo si apre di scatto in una nuvola di rosmarino che lo
-- sbalza in aria: "CHE PROFUMINO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARAMEL = Color3.fromRGB(190, 120, 60)
	local TWINE = Color3.fromRGB(245, 240, 225)
	local HERB = Color3.fromRGB(80, 150, 70)

	local function roll(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cC = item.colors[1] or CARAMEL
		local c = G.fxColor(item.fx, cC)
		local start = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(start, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		S.hold(me, 2.8)
		me.facing = d
		S.say(me.model, "OINK! A ROTOLO!", cC, 0.7)
		local dist = Vector3.new(P.X - start.X, 0, P.Z - start.Z).Magnitude
		local A = start + d * math.min(3, dist * 0.3) + UP * 1.3
		local B = start + d * math.max(dist - 1.5, dist * 0.6) + UP * 1.3
		local Bg = B - UP * 1.3
		local L = 3.2
		local body = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 0.3, 0.3), color = cC, life = L, cf = CFrame.new(A) })
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 0.3, 0.3), color = TWINE, life = L, cf = CFrame.new(A) })
		end
		local st = { pos = A, spin = 0, dia = 0.3, on = { true, true, true } }
		S.loop(function(dt, tt)
			if not body.Parent then
				return false
			end
			local f = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(-st.spin, 0, 0)
			body.Size = Vector3.new(3.6, st.dia, st.dia)
			body.CFrame = f
			for i = 1, 3 do
				if st.on[i] then
					rings[i].Size = Vector3.new(0.25, st.dia + 0.15, st.dia + 0.15)
					rings[i].CFrame = f * CFrame.new(-1.2 + (i - 1) * 1.2, 0, 0)
				end
			end
			return S.alive(rec)
		end, L)
		S.anim(0.3, function(a)
			st.dia = 0.3 + 2.3 * S.ease.back(a)
		end)
		-- la striscia d'avviso
		S.part({ size = Vector3.new(3.6, 0.1, (B - A).Magnitude + 2), cf = CFrame.lookAt((A + B) / 2 - UP * 1.2, (A + B) / 2 - UP * 1.2 + d), color = c, neon = true, transp = 0.55, life = 0.75 })
		S.warn(P, 3.5, 0.75, c)
		local seen = {}
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", (A + B) / 2 + UP * 4, { tx = "ROTOLA!", c = cC, size = 1.1 })
				local last = A
				S.anim(0.5, function(a)
					local p = A:Lerp(B, a)
					st.pos = p
					st.spin = a * 8
					S.sweep(me, last, p, 2.8, 6 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
					last = p
				end)
			end },
			{ 1.3, function()
				S.warn(Bg, 4, 1.1, HERB)
			end },
		})
		for i = 1, 3 do
			G.after(1.35 + i * 0.25, function()
				if not body.Parent then
					return
				end
				st.on[i] = false
				S.show("label", Bg + UP * (4 + i * 0.5), { tx = "TAC!", c = TWINE, size = 0.8 })
				S.fly(rings[i], rings[i].Position, S.ground(Bg + d * 2 + Vector3.new(i - 2, 0, 1) * 3) + UP * 0.2, 0.4, 3, function()
					S.fade(rings[i], 0.3)
				end, 1)
			end, "porchetta spago")
		end
		S.seq({
			{ 2.45, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.2, function(a)
					st.dia = 2.6 + 2.5 * a
				end, function()
					S.fade(body, 0.3)
				end)
				S.show("props", Bg + UP, { c = HERB, n = 10, mode = "wedge" })
				S.show("smoke", Bg + UP, { c = Color3.fromRGB(200, 230, 190), n = 3 })
				S.say(Bg + UP * 5, "CHE PROFUMINO!", HERB, 0.8)
				S.hit(me, Bg, 4, 7 * k, { knock = 14, up = 18, fx = item.fx, bag = rec })
			end },
			{ 2.8, function()
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.8,
				fn = function(me, t)
					return roll(me, t, rec)
				end,
			}
		end,
	}
end
