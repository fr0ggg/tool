-- TETTIGONIA (stella R, summon): le tre cavallette verdi saltano addosso ai nemici come sempre. Ogni tanto la
-- prima fa il SALTO IN LUNGO: srotola un metro giallo fino al nemico, sotto di lui spunta la buca di sabbia
-- (il cerchio e' l'avviso), si da' la carica "UN... DUE... TRE!" e vola in un arco altissimo atterrandogli
-- addosso in una nuvola di sabbia: "SABBIA!". Poi spunta il cartello col suo record in metri.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(120, 210, 80)
	local TAPE = Color3.fromRGB(250, 215, 50)
	local SAND = Color3.fromRGB(235, 205, 140)
	local WOOD = Color3.fromRGB(150, 105, 60)

	local function longJump(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cL = item.colors[1] or LEAF
		local c = G.fxColor(item.fx, cL)
		local L = 3.4
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local dist = (P - O).Magnitude
		S.hold(me, L)
		local h0 = me.hover or 0
		S.say(model, "SALTO IN LUNGO!", cL, 0.7)
		-- il metro che si srotola e la buca di sabbia
		local tape = S.part({ size = Vector3.new(0.9, 0.06, 0.1), color = TAPE, life = L })
		local pit = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.5, 0.5), color = SAND, mat = "Sand", life = L, cf = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2) })
		local marks = {}
		for i = 1, 4 do
			marks[i] = S.part({ size = Vector3.new(0.9, 0.08, 0.15), color = Color3.fromRGB(30, 30, 30), transp = 1, life = L })
		end
		S.anim(0.45, function(a)
			local len = math.max(0.1, dist * S.ease.out(a))
			tape.Size = Vector3.new(0.9, 0.06, len)
			tape.CFrame = CFrame.lookAt(O + UP * 0.06 + d * (len / 2), O + UP * 0.06 + d * len)
			for i = 1, 4 do
				local at = dist * i / 5
				if at <= len then
					marks[i].Transparency = 0
					marks[i].CFrame = CFrame.lookAt(O + UP * 0.09 + d * at, O + UP * 0.09 + d * at + side)
				end
			end
			local r = 0.5 + 6.5 * S.ease.back(a)
			pit.Size = Vector3.new(0.15, r, r)
		end)
		-- la carica: tre saltelli sul posto
		local words = { "UN...", "DUE...", "TRE!" }
		for i = 1, 3 do
			G.after(0.35 + (i - 1) * 0.28, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, words[i], cL, 0.3)
				S.anim(0.24, function(a)
					me.hover = h0 + math.sin(a * math.pi) * 1.2
				end)
			end, "tettigonia carica")
		end
		G.after(1.15, function()
			if me.alive and S.alive(rec) then
				S.warn(P, 3.5, 0.7, c)
			end
		end, "tettigonia avviso")
		-- il grande salto ad arco
		G.after(1.2, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.fx("jump", { c = cL, pos = O })
			S.anim(0.65, function(a)
				me.pos = S.ground(O:Lerp(P, a))
				me.hover = h0 + 10 * 4 * a * (1 - a)
			end, function()
				me.hover = h0
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "SABBIA!", c = SAND, size = 1.3 })
				S.show("props", P + UP * 1, { mode = "ball", c = SAND, n = 12, size = 0.4 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.hit(me, P, 3.5, 8 * k, { knock = 22, up = 8, fx = item.fx, bag = rec })
			end)
		end, "tettigonia salto")
		-- il cartello del record
		G.after(2.1, function()
			if not S.alive(rec) then
				return
			end
			local B = P + side * 4.5
			local pole = S.part({ size = Vector3.new(0.25, 3.5, 0.25), color = WOOD, mat = "Wood", life = 1.3, cf = CFrame.new(B + UP * 1.75) })
			local board = S.part({ size = Vector3.new(3.2, 1.4, 0.2), color = Color3.fromRGB(250, 250, 245), life = 1.3, cf = CFrame.lookAt(B + UP * 3.6, B + UP * 3.6 - d) })
			S.say(board, "RECORD: " .. tostring(math.floor(dist + 0.5)) .. " M!", cL, 1.1)
			S.show("confetti", B + UP * 3, { c = cL, c2 = TAPE, n = 8 })
			S.fade(pole, 1.2)
			S.fade(board, 1.2)
		end, "tettigonia record")
		G.after(3, function()
			S.fade(tape, 0.4)
			S.fade(pit, 0.4)
			for i = 1, 4 do
				S.fade(marks[i], 0.4)
			end
		end, "tettigonia via")
		return true
	end

	return {
		onUnit = function(u, rec)
			-- il salto in lungo lo fa solo la prima cavalletta
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 7,
				range = 28,
				pause = 2.6,
				fn = function(me, t)
					return longJump(me, t, rec)
				end,
			}
		end,
	}
end
