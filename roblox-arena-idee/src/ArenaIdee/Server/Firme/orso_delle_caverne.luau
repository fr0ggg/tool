-- ORSO DELLE CAVERNE (stella R, summon): l'orsone dell'era glaciale abbraccia e stritola come sempre. Ogni
-- tanto pero' sbadiglia, "UAAAH... E' ORA DEL LETARGO!", e dietro al nemico spunta dal terreno la PORTA
-- della sua tana: una lastra di pietra coperta di muschio, alta e stretta (la striscia d'avviso e' dove
-- cadra'). La porta traballa, "TRABALLA...", e cade di piatto sul nemico: "TONFF!". L'orso russa contento,
-- "RONF!", e la porta si sbriciola in sassolini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(135, 125, 115)
	local MOSS = Color3.fromRGB(95, 140, 70)
	local SIGN = Color3.fromRGB(190, 150, 95)

	local function door(me, t, rec)
		if rec.tanaBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.tanaBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(120, 80, 50)
		local c = G.fxColor(item.fx, Color3.fromRGB(230, 180, 90))
		S.hold(me, 2.6)
		local A = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local H = 9
		-- cardine dietro al nemico: la lastra cade verso l'orso e copre il nemico
		local hinge = P + d * (H / 2)
		local base = CFrame.lookAt(hinge, hinge + d)
		local L = 2.8
		local slab = S.part({ size = Vector3.new(6, H, 1.4), color = item.colors[3] or STONE, mat = "Slate", life = L })
		local moss = S.part({ size = Vector3.new(6.2, 0.6, 1.6), color = MOSS, mat = "Grass", life = L })
		local sign = S.part({ size = Vector3.new(3, 1.6, 0.2), color = SIGN, mat = "Wood", life = L })
		local st = { rise = 0, ang = 0 }
		S.loop(function()
			if not slab.Parent then
				return false
			end
			local cf = base * CFrame.new(0, -H * (1 - st.rise), 0) * CFrame.Angles(st.ang, 0, 0)
			slab.CFrame = cf * CFrame.new(0, H / 2, 0)
			moss.CFrame = cf * CFrame.new(0, H + 0.2, 0)
			sign.CFrame = cf * CFrame.new(0, H * 0.62, 0.8)
			return S.alive(rec)
		end, L)
		S.say(me.model, "UAAAH... E' ORA DEL LETARGO!", cB, 0.9)
		S.fx("uproot", { pos = hinge, r = 3 })
		S.anim(0.5, function(a)
			st.rise = S.ease.back(a)
		end)
		S.warn(P, 4.5, 1.3, c)
		S.warn(P - d * 2.5, 3.5, 1.3, c)
		S.seq({
			{ 0.55, function()
				S.say(sign, "TANA CHIUSA", SIGN, 0.8)
				-- traballa avanti e indietro
				S.anim(0.7, function(a)
					st.ang = math.sin(a * math.pi * 4) * 0.12 * a
				end)
			end },
			{ 1.0, function()
				S.say(P + UP * 9, "TRABALLA...", Color3.new(1, 1, 1), 0.5)
			end },
			{ 1.3, function()
				if not S.alive(rec) then
					return
				end
				S.anim(0.25, function(a)
					st.ang = (math.pi / 2) * a * a
				end)
			end },
			{ 1.55, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TONFF!", c = STONE, size = 1.4 })
				S.fx("quake", { pos = P, r = 7 })
				S.show("smoke", P, { c = Color3.fromRGB(190, 180, 160), n = 8 })
				S.hit(me, P - d * 0.5, 5, 10 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
			end },
			{ 2.0, function()
				if me.model and me.model.Parent then
					S.say(me.model, "RONF!", cB, 0.6)
					S.show("glyphs", me.model, { tx = "z", c = Color3.fromRGB(200, 220, 255), n = 4, mode = "rise" })
				end
			end },
			{ 2.3, function()
				S.show("props", P + UP, { c = STONE, n = 8, mode = "cube", dur = 0.6 })
				S.fade(slab, 0.35)
				S.fade(moss, 0.35)
				S.fade(sign, 0.35)
			end },
			{ 2.6, function()
				rec.tanaBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					return door(me, t, rec)
				end,
			}
		end,
	}
end
